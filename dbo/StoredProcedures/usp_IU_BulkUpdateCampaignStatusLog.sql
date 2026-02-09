
CREATE PROCEDURE [dbo].[usp_IU_BulkUpdateCampaignStatusLog] 
    @BrevoReportJSON NVARCHAR(MAX) = NULL,   -- must be a plain string 
    @InvokedBy       VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @InvokedBy IS NULL SET @InvokedBy = SYSTEM_USER;

    IF @BrevoReportJSON IS NULL OR ISJSON(@BrevoReportJSON) = 0
    BEGIN
        RAISERROR('Invalid JSON input provided.', 16, 1);
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @EventArray NVARCHAR(MAX) =
            CASE
                WHEN JSON_VALUE(@BrevoReportJSON, '$.data') IS NOT NULL
                    THEN JSON_QUERY(@BrevoReportJSON, '$.data')
                ELSE
                    @BrevoReportJSON
            END;

        CREATE TABLE #EventsTemp
        (
            BrevoMsgID NVARCHAR(150),
            Status     NVARCHAR(25),
            EventDate  DATETIMEOFFSET(3)
        );

        INSERT INTO #EventsTemp (BrevoMsgID, Status, EventDate)
        SELECT
            J.BrevoMsgID,
            J.Status,
            J.EventDate
        FROM OPENJSON(@EventArray)
        WITH
        (
            BrevoMsgID  NVARCHAR(150)     '$.messageId',
            Status      NVARCHAR(25)      '$.event',
            EventDate   DATETIMEOFFSET(3) '$.date'
        ) AS J
        WHERE J.BrevoMsgID IS NOT NULL;

        -- Materialize ranked events into a temp table
        SELECT *,
               ROW_NUMBER() OVER (
                   PARTITION BY BrevoMsgID
                   ORDER BY 
                       CASE Status
                           WHEN 'unsubscribed' THEN 1
                           WHEN 'spam'         THEN 2
                           WHEN 'hardBounce'   THEN 3
                           WHEN 'softBounce'   THEN 4
                           ELSE 99
                       END ASC,
                       EventDate DESC
               ) AS rn
        INTO #RankedEvents
        FROM #EventsTemp;

        -- Update main log using top-ranked event
        UPDATE L
        SET
            L.Status = CASE
                           WHEN R.Status = 'softBounce' AND L.BounceCount < 3 THEN 'RetryPending'
                           ELSE R.Status
                       END,
            L.BounceCount = CASE
                                WHEN R.Status = 'softBounce' THEN L.BounceCount + 1
                                ELSE L.BounceCount
                            END
        FROM dbo.CandidateCampaignLog AS L
        INNER JOIN #RankedEvents AS R
            ON R.BrevoMsgID = L.BrevoMsgID
        WHERE R.rn = 1;

        -- Insert unsubscribe flags
        INSERT INTO dbo.CandidateFlag (CandidateID, FlagID, Comment, CreatedDate)
        SELECT DISTINCT
               L.CandidateID,
               11,
               'Unsubscribed via ZIP Code Update Campaign by ' + @InvokedBy,
               GETUTCDATE()
        FROM dbo.CandidateCampaignLog AS L
        INNER JOIN #RankedEvents AS R
            ON R.BrevoMsgID = L.BrevoMsgID
        WHERE R.rn = 1
          AND R.Status = 'unsubscribed'
          AND EXISTS (SELECT 1 FROM dbo.CandidateMaster C WHERE C.CandidateID = L.CandidateID)
          AND NOT EXISTS (SELECT 1 FROM dbo.CandidateFlag CF WHERE CF.CandidateID = L.CandidateID AND CF.FlagID = 11);

        COMMIT TRANSACTION;
        PRINT 'Bulk status update with deduplication completed successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END

GO


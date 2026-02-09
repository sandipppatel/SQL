
CREATE PROCEDURE [dbo].[usp_IU_CandidateCampaignLogFailure]
--=====================================================
--Author	    : Vinay Krishna
--Created ON	: 21 July 2025
--Description	: Update Candidate Campaign Log Failure 
--Parameters	: ----------------------
--======================================================
    @FailedBatchJSON NVARCHAR(MAX)=NULL,
    @FailureReason NVARCHAR(500) = 'Unknown API Failure',
    @InvokedBy NVARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @InvokedBy IS NULL SET @InvokedBy = SYSTEM_USER;

    IF ISJSON(@FailedBatchJSON) = 0
    BEGIN
        RAISERROR('Invalid JSON input provided.', 16, 1);
        RETURN;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE LogTable
        SET
            LogTable.Status = 'SendFailed',
            LogTable.FailureReason = @FailureReason
        FROM
            dbo.CandidateCampaignLog AS LogTable
        INNER JOIN
            OPENJSON(@FailedBatchJSON)
            WITH (
                CandidateID INT '$.CandidateID'
            ) AS JsonData ON LogTable.CandidateID = JsonData.CandidateID
        WHERE
            LogTable.Status = 'Queued';

        COMMIT TRANSACTION;
        PRINT 'Batch failure logged successfully from JSON.';

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        ;THROW;
    END CATCH;
END

GO


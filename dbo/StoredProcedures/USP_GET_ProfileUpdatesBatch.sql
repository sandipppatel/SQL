
CREATE PROCEDURE [dbo].[USP_GET_ProfileUpdatesBatch]
    --=====================================================
    -- Author:       vinay krishna
    -- Created ON:   October 08, 2025
    -- Description:  Parses batch of emails, checks if ZIP exists or any resume exists or ProfileUpdatedOn in last 24 hours.
    --               PROFILE_STATUS: 'Yes'=pending (no ZIP & no resume & no recent profile update), 'No'=updated (any of the above).
    --               Includes unmatched emails as 'Yes' (pending).
    -- Version:      1.6 (Added ProfileUpdatedOn proxy for ZIP/resume updates; case-insensitive JOIN)
    --======================================================
    @EmailBatch NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  -- Matches ref for perf

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Step 1: Parse JSON email array into temp table
        CREATE TABLE #TempEmails (Email NVARCHAR(255) PRIMARY KEY);

        INSERT INTO #TempEmails (Email)
        SELECT [value] AS Email
        FROM OPENJSON(@EmailBatch)
        WHERE [value] != '' AND [value] IS NOT NULL;  -- Skip empties/invalids

        -- Step 2: Main query - Check ZIP or any resume or recent profile update per email
        SELECT 
            e.Email,
            CASE 
                WHEN cm.CandidateID IS NULL THEN 'Yes'  -- Unmatched: pending ('Yes')
                WHEN 
                    -- ZIP exists (LEN >=5)
                    EXISTS (
                        SELECT 1
                        FROM dbo.CandidateContactTxn CCT WITH (NOLOCK)
                        INNER JOIN dbo.AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
                        INNER JOIN dbo.ZipCodeMaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
                        WHERE CCT.CandidateID = cm.CandidateID
                          AND ZM.ZipCode IS NOT NULL
                          AND LEN(ZM.ZipCode) >= 5
                    )
                    OR
                    -- Any resume exists (no time window)
                    EXISTS (
                        SELECT 1
                        FROM dbo.CandidateResume CR WITH (NOLOCK)
                        WHERE CR.CandidateID = cm.CandidateID
                    )
                    OR
                    -- Profile updated in last 24 hours (proxy for ZIP/resume change)
                    cm.ProfileUpdatedOn >= DATEADD(HOUR, -24, GETUTCDATE())
                THEN 'No'  -- Updated: 'No'
                ELSE 'Yes'  -- Pending: 'Yes'
            END AS PROFILE_STATUS
        FROM #TempEmails e
        LEFT JOIN dbo.CandidateMaster cm WITH (NOLOCK) ON UPPER(cm.Email) = UPPER(e.Email)  -- Case-insensitive to avoid dups
        ORDER BY e.Email;  -- Consistent output order

        -- Cleanup
        DROP TABLE #TempEmails;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END

GO


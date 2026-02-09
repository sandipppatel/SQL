
CREATE PROCEDURE [dbo].[USP_DELETE_CandidateCampaignLog]
--=====================================================
--Author	    : Vinay Krishna
--Created ON	: 21 July 2025
--Description	: Delete Candidate Campaign Log  
--Parameters	: ----------------------
--======================================================
AS
BEGIN
    SET NOCOUNT ON;

    -- Wrap the entire operation in a TRY/CATCH block for transactional safety.
    BEGIN TRY
        BEGIN TRANSACTION;

        -- A table variable to hold the LogIDs of the records we are about to process.
        DECLARE @LogsToReset TABLE (LogID INT PRIMARY KEY);

        -- Step 1: Find all stale records and insert their IDs into our table variable.
        -- We are now ONLY resetting records stuck in 'Queued' to prevent infinite loops
        -- for records that have permanently failed.
        INSERT INTO @LogsToReset (LogID)
        SELECT LogID
        FROM dbo.CandidateCampaignLog
        WHERE
            -- Condition: Stuck in 'Queued' for more than 2 hours.
            (Status = 'Queued' AND QueuedUTC < DATEADD(hour, -2, GETUTCDATE()));
        
        /*
        -- Step 2: ARCHIVAL LOGIC COMMENTED OUT as requested.
        -- Without an archive table, we cannot safely track retry counts for 'SendFailed' records.
        -- Therefore, we will not reset them automatically to prevent infinite loops.
        -- They will remain in the log for manual investigation.
        
        INSERT INTO dbo.CandidateCampaignLog_Archive
        SELECT *, SYSDATETIMEOFFSET()
        FROM dbo.CandidateCampaignLog
        WHERE LogID IN (SELECT LogID FROM @LogsToReset);
        */

        -- Step 3: Now, safely delete the stale 'Queued' records from the main log table.
        -- This makes them eligible to be picked up again by the campaign.
        DELETE FROM dbo.CandidateCampaignLog
        WHERE LogID IN (SELECT LogID FROM @LogsToReset);
        
        -- Step 4: Return the count of records that were reset.
        -- The Power Automate flow can use this count to decide if it needs to send an alert.
        SELECT COUNT(*) AS ResetRecordCount FROM @LogsToReset;

        COMMIT TRANSACTION;
        PRINT 'Stale queued records reset successfully.';

    END TRY
    BEGIN CATCH
        -- If an error of any kind occurs, roll back the entire transaction to prevent partial data changes.
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Re-throw the original error so that the calling application (Power Automate)
        -- knows that the operation failed.
        ;THROW;
    END CATCH;

END

GO


CREATE PROCEDURE [dbo].[USP_U_CandidateCampaignLog]
--=====================================================
--Author	    : Vinay Krishna & Gemini
--Created ON	: 21 July 2025
--Description	: Optimized procedure to update CandidateCampaignLog using MERGE.
--Parameters	: ----------------------
--======================================================
    @EnrichedBatchJSON NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate the input before proceeding.
    IF ISJSON(@EnrichedBatchJSON) = 0
    BEGIN
        RAISERROR('Invalid JSON input provided to usp_LogBatchSend.', 16, 1);
        RETURN;
    END;

    -- Wrap the operation in a TRY/CATCH block for transactional safety.
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Step 1: Parse the JSON into a temporary table for better performance.
        -- This avoids multiple scans of the JSON data.
        SELECT
            JsonData.CandidateID,
            JsonData.BrevoMsgID,
            JsonData.Status
        INTO
            #JsonTemp
        FROM
            OPENJSON(@EnrichedBatchJSON)
            WITH (
                CandidateID INT          '$.CandidateID',
                BrevoMsgID  NVARCHAR(150)  '$.BrevoMsgID',
                Status      NVARCHAR(25)   '$.Status'
            ) AS JsonData;

        -- Step 2: Use MERGE statement for an atomic and efficient update.
        -- This is the preferred method over UPDATE...JOIN.
        MERGE dbo.CandidateCampaignLog AS Target
        USING #JsonTemp AS Source
        ON (Target.CandidateID = Source.CandidateID)
        WHEN MATCHED AND Target.Status = 'Queued' THEN
            UPDATE SET
                Target.Status = Source.Status,
                Target.BrevoMsgID = Source.BrevoMsgID,
                Target.SentUTC = SYSDATETIMEOFFSET();

        -- Clean up the temporary table.
        DROP TABLE #JsonTemp;

        COMMIT TRANSACTION;
        PRINT 'Bulk log update completed successfully.';

    END TRY
    BEGIN CATCH
        -- If an error occurs, roll back the entire transaction.
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Re-throw the original error so Power Automate knows the step failed.
        ;THROW;
    END CATCH;
END

GO


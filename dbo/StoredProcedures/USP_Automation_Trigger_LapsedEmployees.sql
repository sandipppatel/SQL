

-- =============================================================================
-- Helper SP: USP_Automation_Trigger_LapsedEmployees
-- =============================================================================
CREATE   PROCEDURE [dbo].[USP_Automation_Trigger_LapsedEmployees]
    -- ==================================================================
    -- Author:       vinay krishna
    -- Created ON:    05-Nov-2025
    -- Description:   This SP is called by a daily scheduled Power Automate flow.
    --                It finds all candidates whose employment ended exactly
    --                365 days ago and enrolls them into Campaign 5.
    -- Version:       1.0 - Initial creation.
    -- ==================================================================
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CampaignID_ReEngagement INT = 5;
    DECLARE @StartStepNumber INT = 1;

    BEGIN TRY
        
        -- Find all candidates whose assignment ended exactly one year ago today.
        CREATE TABLE #LapsedEmployees (CandidateID INT PRIMARY KEY);

        INSERT INTO #LapsedEmployees (CandidateID)
        SELECT DISTINCT s.CandidateID
        FROM dbo.Selection s WITH (NOLOCK)
        INNER JOIN dbo.MultipleSelection ms WITH (NOLOCK)
            ON s.SelectionID = ms.SelectionID
        INNER JOIN dbo.OfferAcceptedTxn oat WITH (NOLOCK)
            ON ms.MultipleSelectionID = oat.MultipleSelectionID
        INNER JOIN dbo.EmploymentOfferAcceptedTXN eot WITH (NOLOCK)
            ON oat.OfferAcceptedTXNID = eot.OfferAcceptedTXNID
        INNER JOIN dbo.EmploymentEnd ee WITH (NOLOCK)
            ON eot.EmploymentOATXNID = ee.EmploymentOATXNID
        WHERE
            -- Find assignments that ended on this exact day one year ago.
            CAST(ee.EmploymentExpectedEndDate AS DATE) = CAST(DATEADD(year, -1, GETDATE()) AS DATE)
            -- And ensure they haven't already been enrolled in this campaign.
            AND NOT EXISTS (
                SELECT 1
                FROM dbo.AutomationCampaignSelection acs WITH (NOLOCK)
                WHERE acs.CandidateID = s.CandidateID
                  AND acs.CampaignID = @CampaignID_ReEngagement
            );

        -- If we found any, loop through them and enroll them.
        IF EXISTS (SELECT 1 FROM #LapsedEmployees)
        BEGIN
            DECLARE @CurrentCandidateID INT;
            
            DECLARE candidate_cursor CURSOR FOR
            SELECT CandidateID FROM #LapsedEmployees;

            OPEN candidate_cursor;
            FETCH NEXT FROM candidate_cursor INTO @CurrentCandidateID;

            WHILE @@FETCH_STATUS = 0
            BEGIN
                -- Call our main enrollment SP for each candidate.
                -- This will handle all 3 INSERTS safely.
                EXEC [dbo].[USP_IU_Automation_EnrollCandidate]
                    @CampaignID = @CampaignID_ReEngagement,
                    @CandidateID = @CurrentCandidateID,
                    @RequirementID = NULL,
                    @StartAtStepNumber = @StartStepNumber;

                FETCH NEXT FROM candidate_cursor INTO @CurrentCandidateID;
            END

            CLOSE candidate_cursor;
            DEALLOCATE candidate_cursor;
        END
        
        DROP TABLE #LapsedEmployees;

    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
        THROW;
    END CATCH;

    SET NOCOUNT OFF;
END

GO


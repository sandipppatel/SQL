

-- =============================================================================
-- Helper SP: USP_Automation_EnrollFromInterviewDetail
-- =============================================================================
CREATE   PROCEDURE [dbo].[USP_Automation_EnrollFromInterviewDetail]
    -- ==================================================================
    -- Author:        Vinay Krishna
    -- Created ON:    05-Nov-2025
    -- Description:   This SP is called by the Power Automate trigger for
    --                'InterviewDetail'. It traces the IDs backward to find
    --                the CandidateID and RequirementID, then calls the
    --                main enrollment SP.
    -- Version:       1.0 - Initial creation.
    -- ==================================================================
    @InterviewDetailID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- We don't need a full transaction here, as the enrollment SP handles that.
        
        -- == 1. DECLARE VARIABLES ==
        DECLARE @CandidateID INT;
        DECLARE @RequirementID INT;
        DECLARE @CampaignID INT = 3; -- Hardcoded for Interview Campaign
        DECLARE @StartStepNumber INT = 1; --needs to be changed to 2 if there is already an existing interview confirmation email system
        DECLARE @InterviewDateTime DATETIME;
        DECLARE @InterviewResultID INT;

        -- == 2. FIND THE CANDIDATE AND REQUIREMENT ==
        -- This query traces the IDs backward from InterviewDetail to Selection
        SELECT TOP 1
            @CandidateID = s.CandidateID,
            @RequirementID = s.RequirementID,
            @InterviewDateTime = idtl.InterviewDateTime,
            @InterviewResultID = idtl.InterviewResultID
        FROM
            dbo.InterviewDetail idtl WITH (NOLOCK)
        INNER JOIN
            dbo.InterviewTXN itxn WITH (NOLOCK) ON idtl.InterviewID = itxn.InterviewID
        INNER JOIN
            dbo.MultipleSelection ms WITH (NOLOCK) ON itxn.MultipleSelectionID = ms.MultipleSelectionID
        INNER JOIN
            dbo.Selection s WITH (NOLOCK) ON ms.SelectionID = s.SelectionID
        WHERE
            idtl.InterviewDetailID = @InterviewDetailID;

        -- == 3. VERIFY AND ENROLL ==
        -- We must check all conditions *before* enrolling.
        IF @CandidateID IS NOT NULL
           AND @InterviewResultID = 11 -- 'Interview Scheduled'
           AND @InterviewDateTime > GETDATE() -- Must be in the future
        BEGIN
            -- All checks passed. Call the main enrollment SP.
            EXEC [dbo].[USP_IU_Automation_EnrollCandidate]
                @CampaignID = @CampaignID,
                @CandidateID = @CandidateID,
                @RequirementID = @RequirementID,
                @StartAtStepNumber = @StartStepNumber;
        END
        -- If the checks fail (e.g., it wasn't a "Scheduled" status, or it's in the past),
        -- the SP simply does nothing, and the candidate is not enrolled.

    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
        THROW;
    END CATCH;

    SET NOCOUNT OFF;
END

GO


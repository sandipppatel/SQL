

-- =============================================================================
-- Main Stored Procedure: USP_IU_Automation_EnrollCandidate
-- =============================================================================
CREATE   PROCEDURE [dbo].[USP_IU_Automation_EnrollCandidate]
    -- ==================================================================
    -- Author:        Vinay Krishna
    -- Created ON:    04-Nov-2025
    -- Description:   This SP is called by Power Automate triggers to enroll
    --                a single candidate into a specific campaign. It performs
    --                the 3 required INSERTS to start the campaign.
    -- Version:       1.0 - Initial creation.
    -- ==================================================================
    @CampaignID INT,
    @CandidateID INT,
    @RequirementID INT = NULL,
    @StartAtStepNumber INT = 1 -- Most campaigns start at step 1. Campaign 4 will pass 2.
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- == 1. VALIDATE THE REQUEST ==
        
        -- Find the StepID for the requested starting step.
        DECLARE @StartStepID INT;
        SELECT @StartStepID = CampaignStepID
        FROM dbo.AutomationCampaignSteps WITH (NOLOCK)
        WHERE CampaignID = @CampaignID AND StepNumber = @StartAtStepNumber;

        -- If no starting step is found, it's a configuration error.
        IF @StartStepID IS NULL
        BEGIN
            THROW 50001, 'Configuration error: Cannot find starting step for this campaign.', 1;
        END

        -- Check if this candidate is already in this exact campaign.
        -- This makes the SP "idempotent" (safe to run multiple times by accident).
        IF EXISTS (
            SELECT 1
            FROM dbo.AutomationCampaignSelection WITH (NOLOCK)
            WHERE CandidateID = @CandidateID
              AND CampaignID = @CampaignID
              -- For job-specific campaigns, check the RequirementID
              AND (RequirementID = @RequirementID OR (RequirementID IS NULL AND @RequirementID IS NULL))
        )
        BEGIN
            -- This candidate is already enrolled. Exit gracefully.
            RETURN;
        END

        -- == 2. BEGIN ENROLLMENT TRANSACTION ==
        BEGIN TRANSACTION;

        DECLARE @NewSelectionCampaignID INT;
        DECLARE @CurrentDateTime DATETIME = GETDATE();

        -- a. Insert into the main selection table.
        -- Set NextActionDueDate to NOW to have the Mail Carrier pick it up immediately.
        INSERT INTO dbo.AutomationCampaignSelection (
            CampaignID,
            CandidateID,
            RequirementID,
            CampaignStatusID,
            NextActionDueDate,
            CreatedDate
        )
        VALUES (
            @CampaignID,
            @CandidateID,
            @RequirementID,
            1, -- 1 = Active
            CASE 
    WHEN @CampaignID = 4 THEN 
        DATEADD(DAY, ISNULL((SELECT NoOfDaysInterval 
                              FROM dbo.AutomationCampaignSteps 
                              WHERE CampaignStepID = @StartStepID), 0), @CurrentDateTime)
    ELSE 
        @CurrentDateTime
END,
            @CurrentDateTime
        );

        -- b. Get the new primary key (as per admin feedback for mapping)
        SET @NewSelectionCampaignID = SCOPE_IDENTITY();

        -- c. Insert the first history record into the "MultipleSelection" log.
        INSERT INTO dbo.AutomationMultipleSelectionCampaign (
            SelectionCampaignID,
            StepID,
            UserID,
            CreatedDate
        )
        VALUES (
            @NewSelectionCampaignID,
            @StartStepID,
            NULL, -- Executed by the system
            @CurrentDateTime
        );

        -- d. Insert the initial "current step" pointer into the "SingleSelection" table.
        INSERT INTO dbo.AutomationSingleSelectionCampaign (
            SelectionCampaignID,
            StepID,
            CreatedDate,
            UpdatedDate
        )
        VALUES (
            @NewSelectionCampaignID,
            @StartStepID,
            @CurrentDateTime,
            @CurrentDateTime
        );

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        -- Log the error
        EXEC dbo.uspErrorHandling;

        -- Re-throw the error so Power Automate knows the SP call failed.
        THROW;
    END CATCH;

    SET NOCOUNT OFF;
END

GO


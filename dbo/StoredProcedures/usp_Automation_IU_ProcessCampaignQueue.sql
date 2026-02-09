-- =============================================================================
-- Main Stored Procedure: usp_Automation_IU_ProcessCampaignQueue
-- =============================================================================
CREATE   PROCEDURE [dbo].[usp_Automation_IU_ProcessCampaignQueue]
    -- ==================================================================
    -- Author:        Gemini
    -- Created ON:    19-Oct-2025
    -- Description:   "The Mail Carrier." This is the main engine of the campaign
    --                system. It runs on a frequent schedule (e.g., every 5-15 mins)
    --                to find all due actions and process them.
    -- Version:       1.0 - Initial version for "New Candidate Drip" campaign.
    -- ==================================================================
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- == 1. GET THE QUEUE ==
        -- Find all candidates in active campaigns whose next step is due.
        DECLARE @Queue TABLE (
            SelectionCampaignID INT,
            CandidateID INT,
            RequirementID INT,
            CurrentStepID INT
        );

        INSERT INTO @Queue (SelectionCampaignID, CandidateID, RequirementID, CurrentStepID)
        SELECT
            ACS.SelectionCampaignID,
            ACS.CandidateID,
            ACS.RequirementID,
            ASS.StepID
        FROM
            dbo.AutomationCampaignSelection AS ACS WITH (NOLOCK)
        INNER JOIN
            dbo.AutomationSingleSelectionCampaign AS ASS WITH (NOLOCK) ON ACS.SelectionCampaignID = ASS.SelectionCampaignID
        WHERE
            ACS.CampaignStatusID = 1 -- 1 = Active
            AND ACS.NextActionDueDate <= GETDATE();

        -- If the queue is empty, there's nothing to do. Exit gracefully.
        IF (SELECT COUNT(*) FROM @Queue) = 0
        BEGIN
            RETURN;
        END

        -- == 2. LOOP THROUGH THE QUEUE ==
        -- Process one candidate at a time.
        DECLARE @Current_SelectionCampaignID INT;

        WHILE (SELECT COUNT(*) FROM @Queue) > 0
        BEGIN
            -- Get the next item from our queue
            SELECT TOP 1 @Current_SelectionCampaignID = SelectionCampaignID FROM @Queue;

            BEGIN TRANSACTION; -- Start a new transaction for each candidate

            -- == 3. GET INSTRUCTIONS FOR THE CURRENT STEP ==
            DECLARE @CandidateID INT, @RequirementID INT, @CurrentStepID INT;
            DECLARE @ActionType NVARCHAR(50), @ConditionLogic NVARCHAR(MAX), @TemplateId INT;
            DECLARE @NextStep_Success INT, @NextStep_Fail INT;

            -- Get the candidate's current state from the queue
            SELECT @CandidateID = CandidateID, @RequirementID = RequirementID, @CurrentStepID = CurrentStepID
            FROM @Queue WHERE SelectionCampaignID = @Current_SelectionCampaignID;

            -- Get the instructions for this step from our "instruction manual"
            SELECT
                @ActionType = ActionType,
                @ConditionLogic = ConditionLogic,
                @TemplateId = TenantTemplateTxnId,
                @NextStep_Success = NextStepID_Success,
                @NextStep_Fail = NextStepID_Fail
            FROM dbo.AutomationCampaignSteps WITH (NOLOCK) WHERE CampaignStepID = @CurrentStepID;

            DECLARE @ConditionResult BIT = 1; -- Assume success unless a condition check fails

            -- == 4. EVALUATE CONDITIONS (IF ANY) ==
            IF @ActionType = 'Condition'
            BEGIN
                -- This is where we add logic for our condition checks.
                IF @ConditionLogic = 'ProfileIsComplete = TRUE'
                BEGIN
                    -- Logic adapted from USP_IU_CandidateLockBatch to determine if a profile is complete.
                    -- A profile is considered INCOMPLETE if it's missing a valid ZIP, has no resume, or the resume is too old.
                    -- Therefore, a profile is COMPLETE if none of those conditions are met.

                    DECLARE @IsProfileIncomplete BIT = 0;

                    -- 1. Check for missing a valid ZIP code.
                    IF NOT EXISTS (
                        SELECT 1
                        FROM dbo.CandidateContactTxn CCT WITH (NOLOCK)
                        INNER JOIN dbo.AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
                        INNER JOIN dbo.ZipCodeMaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
                        WHERE CCT.CandidateID = @CandidateID AND ZM.ZipCode IS NOT NULL AND LEN(ZM.ZipCode) >= 5
                    )
                    BEGIN
                        SET @IsProfileIncomplete = 1;
                    END

                    -- 2. Check for resume issues (only if ZIP code exists).
                    IF @IsProfileIncomplete = 0
                    BEGIN
                        -- Check if there's no resume at all.
                        IF NOT EXISTS (SELECT 1 FROM dbo.CandidateResume CR WITH (NOLOCK) WHERE CR.CandidateID = @CandidateID)
                        BEGIN
                            SET @IsProfileIncomplete = 1;
                        END
                        -- Else, check if the most recent resume is older than 3 years.
                        ELSE IF EXISTS (
                            SELECT 1
                            FROM dbo.CandidateResume CR WITH (NOLOCK)
                            WHERE CR.CandidateID = @CandidateID
                            GROUP BY CR.CandidateID
                            HAVING MAX(CR.CreatedDate) < DATEADD(YEAR, -3, GETDATE())
                        )
                        BEGIN
                            SET @IsProfileIncomplete = 1;
                        END
                    END

                    -- Set the final result based on the check.
                    -- If the profile is incomplete, the condition "ProfileIsComplete = TRUE" fails.
                    SET @ConditionResult = IIF(@IsProfileIncomplete = 1, 0, 1); -- 0 = FAIL, 1 = SUCCESS
                END
                -- Add more 'ELSE IF' blocks here for other conditions like 'EngagementScore', etc.
            END

            -- == 5. PERFORM THE ACTION (SEND EMAIL) ==
            IF @ActionType = 'SendEmail' OR (@ActionType = 'SendEmailWithCondition' AND @ConditionResult = 1)
            BEGIN
                -- Gather data needed for hashtag replacement
                DECLARE @FirstName NVARCHAR(100), @Email NVARCHAR(255);
                SELECT @FirstName = FirstName, @Email = Email FROM dbo.CandidateMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID;

                -- Get the email template
                DECLARE @EmailSubject_Template NVARCHAR(MAX), @EmailBody_Template NVARCHAR(MAX);
                SELECT @EmailSubject_Template = Subject, @EmailBody_Template = Body FROM dbo.TenantTemplateTxn WITH (NOLOCK) WHERE TenantTemplateTxnId = @TemplateId;

                -- Replace hashtags
                DECLARE @FinalSubject NVARCHAR(MAX) = REPLACE(@EmailSubject_Template, '#first-name#', @FirstName);
                DECLARE @FinalBody NVARCHAR(MAX) = REPLACE(@EmailBody_Template, '#first-name#', @FirstName);
                
                -- Call the existing "Processor SP" to log and send the email.
                DECLARE @EmailTemplates TT_SC_EmailTemplateType;
                INSERT INTO @EmailTemplates (EmailTo, EmailSubject, EmailBody, TenantTemplateTxnID)
                VALUES (@Email, @FinalSubject, @FinalBody, @TemplateId);

                EXEC [dbo].[Usp_SC_CaseManagement_Get_PreparedEmailTemplatesForTicket] @EmailTemplates;
            END

            -- == 6. UPDATE STATE TO THE NEXT STEP ==
            DECLARE @NextStepID INT = IIF(@ConditionResult = 1, @NextStep_Success, @NextStep_Fail);

            IF @NextStepID IS NOT NULL
            BEGIN
                -- Get the delay for the *next* step from the instruction manual.
                DECLARE @NextDelay_Days INT;
                SELECT @NextDelay_Days = NoOfDaysInterval FROM dbo.AutomationCampaignSteps WITH (NOLOCK) WHERE CampaignStepID = @NextStepID;

                -- a. Update the "SingleSelection" to point to the new current step.
                UPDATE dbo.AutomationSingleSelectionCampaign
                SET StepID = @NextStepID,
                    UpdatedDate = GETDATE()
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                -- b. Insert a new record into the history log.
                INSERT INTO dbo.AutomationMultipleSelectionCampaign (SelectionCampaignID, StepID, UserID)
                VALUES (@Current_SelectionCampaignID, @NextStepID, NULL); -- System action

                -- c. Update the main selection record with the new due date.
                UPDATE dbo.AutomationCampaignSelection
                SET NextActionDueDate = DATEADD(day, @NextDelay_Days, GETDATE())
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END
            ELSE -- The campaign has ended for this user.
            BEGIN
                -- Mark the campaign as completed.
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID = 0, -- 0 = Inactive/Completed
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END
            
            -- Remove the processed item from our in-memory queue and commit the transaction for this candidate.
            DELETE FROM @Queue WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            COMMIT TRANSACTION;

        END -- End of WHILE loop

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Call your standard error handling procedure
        EXEC dbo.uspErrorHandling;
        
        -- Re-throw the error to ensure the SQL Agent job knows it failed.
        THROW;
    END CATCH;

    SET NOCOUNT OFF;
END

GO


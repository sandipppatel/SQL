

-- =============================================================================
-- Main Stored Procedure: USP_Automation_Run_PreviouslyEngaged
-- =============================================================================
CREATE PROCEDURE [dbo].[USP_Automation_Run_PreviouslyEngaged]
    -- ==================================================================
    -- Author:        vinay krishna
    -- Created ON:    05-Nov-2025
    -- Description:   "Campaign Runner" for Campaign 5 (Previously Engaged Candidates).
    --                This SP finds and processes all due steps for this
    --                re-engagement campaign.
    -- Version:       1.2 - Insert emails directly into EmailToCandidate
    -- ==================================================================
    @BatchSize INT = 1000 -- Process in batches of 1000 for performance
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- == 1. GET STATIC CONFIGURATION FROM AppConfig ==
        DECLARE @site_url NVARCHAR(255) = (
            SELECT TOP 1 KeyValue
            FROM dbo.AppConfig WITH (NOLOCK)
            WHERE KeyText = 'TalentArbor.SiteUrl'
        );

        DECLARE @link_login NVARCHAR(255)            = 'https://talentarbor.com/login';            -- TODO: AppConfig
        DECLARE @link_mail_image NVARCHAR(255)       = 'https://img.mailinblue.com/2276992/images/rnb/original/610050c975eca4758a5da658.png';
        DECLARE @link_facebook NVARCHAR(255)         = 'https://www.facebook.com/RangamInc/';
        DECLARE @link_twitter NVARCHAR(255)          = 'https://x.com/Rangam_inc';
        DECLARE @link_linkedin NVARCHAR(255)         = 'https://www.linkedin.com/company/rangam-inc/';
        DECLARE @link_instagram NVARCHAR(255)        = 'https://www.instagram.com/rangam_inc/';
        DECLARE @link_privacy_policy NVARCHAR(255)   = 'https://talentarbor.com/privacy-policy';
        DECLARE @link_terms NVARCHAR(255)            = 'https://talentarbor.com/terms-of-use';
        DECLARE @link_contact NVARCHAR(255)          = 'https://talentarbor.com/contact-us';
        DECLARE @link_unsubscribe NVARCHAR(255)      = '{{ unsubscribe }}';
        DECLARE @link_job_alert_signup NVARCHAR(255) = 'https://talentarbor.com/job-alerts';

        -- == 2. GET THE BATCH TO PROCESS ==
        IF OBJECT_ID('tempdb..#Queue') IS NOT NULL DROP TABLE #Queue;

        CREATE TABLE #Queue
        (
            RowNum              INT IDENTITY(1,1) PRIMARY KEY,
            SelectionCampaignID INT,
            CandidateID         INT,
            RequirementID       INT,      -- Will be NULL for this campaign
            CurrentStepID       INT,
            CampaignStartDate   DATETIME
        );

        INSERT INTO #Queue
        (
            SelectionCampaignID,
            CandidateID,
            RequirementID,
            CurrentStepID,
            CampaignStartDate
        )
        SELECT TOP (@BatchSize)
            ACS.SelectionCampaignID,
            ACS.CandidateID,
            ACS.RequirementID,
            ASS.StepID,
            ACS.CreatedDate
        FROM dbo.AutomationCampaignSelection AS ACS WITH (NOLOCK)
        INNER JOIN dbo.AutomationSingleSelectionCampaign AS ASS WITH (NOLOCK)
            ON ACS.SelectionCampaignID = ASS.SelectionCampaignID
        WHERE ACS.CampaignID       = 5      -- Campaign 5
          AND ACS.CampaignStatusID = 1      -- Active
          AND ACS.NextActionDueDate <= GETDATE()
        ORDER BY ACS.NextActionDueDate ASC;

        IF NOT EXISTS (SELECT 1 FROM #Queue)
        BEGIN
            DROP TABLE #Queue;
            RETURN;
        END

        -- == 3. LOOP THROUGH THE BATCH ==
        DECLARE @CurrentRow INT = 1;
        DECLARE @MaxRow    INT = (SELECT COUNT(*) FROM #Queue);
        DECLARE @Current_SelectionCampaignID INT;

        WHILE @CurrentRow <= @MaxRow
        BEGIN
            -- Per-row variables
            DECLARE
                @CampaignID        INT = 5,
                @CandidateID       INT,
                @RequirementID     INT,
                @CurrentStepID     INT,
                @CampaignStartDate DATETIME;

            DECLARE
                @ActionType       NVARCHAR(50),
                @ConditionLogic   NVARCHAR(MAX),
                @TemplateId       INT,
                @NextStep_Success INT,
                @NextStep_Fail    INT;

            DECLARE
                @ConditionResult  BIT = 1,
                @NextStepID       INT,
                @NextDelay_Days   INT,
                @NewActionDueDate DATETIME;

            SELECT
                @Current_SelectionCampaignID = SelectionCampaignID,
                @CandidateID        = CandidateID,
                @RequirementID      = RequirementID,
                @CurrentStepID      = CurrentStepID,
                @CampaignStartDate  = CampaignStartDate
            FROM #Queue
            WHERE RowNum = @CurrentRow;

            BEGIN TRY
                BEGIN TRANSACTION;

                -- Step meta
                SELECT
                    @ActionType       = ACS.ActionType,
                    @ConditionLogic   = ACS.ConditionLogic,
                    @TemplateId       = ACS.TenantTemplateTxnId,
                    @NextStep_Success = ACS.NextStepID_Success,
                    @NextStep_Fail    = ACS.NextStepID_Fail
                FROM dbo.AutomationCampaignSteps ACS WITH (NOLOCK)
                WHERE ACS.CampaignStepID = @CurrentStepID;

                -- == 4. PRE-FLIGHT CHECK ==
                DECLARE @IsOkToProceed BIT = 1;

                -- If candidate has a new submission AFTER campaign start, stop this campaign.
                IF EXISTS (
                    SELECT 1
                    FROM dbo.Selection s WITH (NOLOCK)
                    INNER JOIN dbo.MultipleSelection ms WITH (NOLOCK)
                        ON s.SelectionID = ms.SelectionID
                    WHERE s.CandidateID   = @CandidateID
                      AND ms.ActionTaken  = 3   -- Submission
                      AND ms.ActionTakenDate > @CampaignStartDate
                )
                BEGIN
                    SET @IsOkToProceed = 0;
                END

                -- == 5. CONDITIONS (no branches for this campaign) ==
                IF @ActionType = 'Condition'
                BEGIN
                    SET @ConditionResult = 0;
                END

                -- == 6. PERFORM THE ACTION ==
                IF @IsOkToProceed = 1
                BEGIN
                    IF @ActionType = 'SendEmail'
                    BEGIN
                        -- Candidate basics
                        DECLARE
                            @FirstName NVARCHAR(100),
                            @LastName  NVARCHAR(100),
                            @Email     NVARCHAR(255);

                        SELECT
                            --@FirstName = FirstName,
							@FirstName = UPPER(LEFT(FirstName, 1)) + LOWER(SUBSTRING(FirstName, 2, LEN(FirstName))),
                            @LastName  = LastName,
                            @Email     = Email
                        FROM dbo.CandidateMaster WITH (NOLOCK)
                        WHERE CandidateID = @CandidateID;

                        -- Template data (include Title for #JobsTable# condition)
                        DECLARE
                            @EmailSubject_Template NVARCHAR(MAX),
                            @EmailBody_Template    NVARCHAR(MAX),
                            @TemplateTitle         NVARCHAR(255);

                        SELECT
                            @EmailSubject_Template = Subject,
                            @EmailBody_Template    = Body,
                            @TemplateTitle         = Title
                        FROM dbo.TenantTemplateTxn WITH (NOLOCK)
                        WHERE TenantTemplateTxnId = @TemplateId;

                        -- Guard: no email, skip sending but still advance step
                        IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = ''
                        BEGIN
                            GOTO SkipSend_EmailOnlyUpdateState;
                        END

                        -- Base replacements
                        DECLARE @FinalSubject NVARCHAR(MAX) =
                            REPLACE(@EmailSubject_Template, '#first-name#', ISNULL(@FirstName, ''));
                        DECLARE @FinalBody NVARCHAR(MAX) =
                            REPLACE(@EmailBody_Template,    '#first-name#', ISNULL(@FirstName, ''));

                        -- Static links
                        SET @FinalBody = REPLACE(@FinalBody, '#link-login#',             @link_login);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-mail-image#',        @link_mail_image);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-facebook#',          @link_facebook);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-twitter#',           @link_twitter);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-linkedin#',          @link_linkedin);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-instagram#',         @link_instagram);
                        SET @FinalBody = REPLACE(@FinalBody, '#site-url#',               @site_url);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-privacy-policy#',    @link_privacy_policy);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-terms#',             @link_terms);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-contact#',           @link_contact);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-unsubscribe#',       @link_unsubscribe);
                        SET @FinalBody = REPLACE(@FinalBody, '#link-job-alert-signup#',  @link_job_alert_signup);

                        ----------------------------------------------------------------
                        -- 6.a JOB RECOMMENDATIONS (#JobsTable#) FOR URGENCY TEMPLATE
                        ----------------------------------------------------------------
                        IF @TemplateTitle = 'Re-engagement - 5 - Urgency'
                        BEGIN
                            DECLARE @JobsHTML NVARCHAR(MAX), @TotalJobs INT;

                            EXEC dbo.Usp_Automation_BuildJobsTable
                                @MaxRows       = 3,
								@CandidateID = @CandidateID,
                                @CompanyID = 1,
                                @JobsHtmlOut   = @JobsHTML OUTPUT,
                                @TotalCountOut = @TotalJobs OUTPUT;

                            SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', ISNULL(@JobsHTML, ''));
                        END
                        ELSE
                        BEGIN
                            -- Clean up placeholder if present in other templates
                            SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', '');
                        END

                        ----------------------------------------------------------------
                        -- 6.b GLOBAL SUCCESS STORY (TemplateId = 1767)
                        --     Use the most recent active hire across the whole database
                        ----------------------------------------------------------------
                        IF @TemplateId = 1767
                        BEGIN
                            DECLARE
                                @StoryRole       NVARCHAR(255),
                                @StoryEmployer   NVARCHAR(255),
                                @StoryInitials   NVARCHAR(10);

                            SELECT TOP 1
                                @StoryRole     = JT.JobTitleText,
                                @StoryEmployer = CM.ClientName,
                                @StoryInitials =
                                    LEFT(ISNULL(Cand.FirstName, ''), 1) +
                                    LEFT(ISNULL(Cand.LastName,  ''), 1)
                            FROM dbo.Selection s               WITH (NOLOCK)
                            INNER JOIN dbo.MultipleSelection ms WITH (NOLOCK)
                                ON s.SelectionID = ms.SelectionID
                            INNER JOIN dbo.OfferAcceptedTxn oat WITH (NOLOCK)
                                ON ms.MultipleSelectionID = oat.MultipleSelectionID
                            INNER JOIN dbo.OfferAcceptedMaster oam WITH (NOLOCK)
                                ON oat.OfferAcceptedID = oam.OfferAcceptedID
                            INNER JOIN dbo.EmploymentOfferAcceptedTXN eot WITH (NOLOCK)
                                ON oat.OfferAcceptedTXNID = eot.OfferAcceptedTXNID
                            INNER JOIN dbo.EmploymentEnd ee WITH (NOLOCK)
                                ON eot.EmploymentOATXNID = ee.EmploymentOATXNID
                            INNER JOIN dbo.RequirementMaster RM WITH (NOLOCK)
                                ON s.RequirementID = RM.RequirementID
                            INNER JOIN dbo.JobTitleMaster JT WITH (NOLOCK)
                                ON RM.JobTitleID = JT.JobTitleID
                            INNER JOIN dbo.ClientMaster CM WITH (NOLOCK)
                                ON RM.ClientID = CM.ClientID
                            INNER JOIN dbo.CandidateMaster Cand WITH (NOLOCK)
                                ON Cand.CandidateID = s.CandidateID
                            WHERE oam.HiringStatusID = 2
                              AND (ee.EmploymentExpectedEndDate IS NULL
                                   OR ee.EmploymentExpectedEndDate >= GETDATE())
                            ORDER BY ISNULL(ee.EmploymentExpectedEndDate, GETDATE()) DESC;

                            SET @FinalBody = REPLACE(
                                @FinalBody,
                                '#success-story-quote#',
                                'Here''s one of our recent success stories from a candidate placed through Rangam.'
                            );

                            SET @FinalBody = REPLACE(
                                @FinalBody,
                                '#success-story-name#',
                                ISNULL(@StoryInitials, 'One of our candidates')
                            );

                            SET @FinalBody = REPLACE(
                                @FinalBody,
                                '#success-story-role#',
                                ISNULL(@StoryRole, 'a great role')
                            );

                            SET @FinalBody = REPLACE(
                                @FinalBody,
                                '#company-name#',
                                ISNULL(@StoryEmployer, 'a great employer')
                            );
                        END

                        ----------------------------------------------------------------
                        -- 6.c INSERT EMAIL DIRECTLY INTO EmailToCandidate
                        ----------------------------------------------------------------
                        DECLARE @FromEmailID INT =
                        (
                            SELECT TOP 1 FromEmailID
                            FROM dbo.FromEmailMaster WITH (NOLOCK)
                            WHERE Email LIKE '%staffing@rangam.com%'
                            ORDER BY FromEmailID
                        );

                        IF @FromEmailID IS NULL SET @FromEmailID = 1;  -- Fallback

                        DECLARE @EmailSentTypeID INT = 4;  -- automation
                        DECLARE @UserTypeID INT = 1;      -- candidate
                        DECLARE @UserID INT = 1;          -- system/automation user
                        DECLARE @CompanyID TINYINT = 1;   -- default company

                        INSERT INTO dbo.EmailToCandidate
                        (
                            FromEmailID,
                            EmailTo,
                            EmailSubject,
                            EmailBody,
                            EmailSentDate,
                            EmailSentTypeID,
                            RequirementID,
                            UserID,
                            CompanyID,
                            UserTypeID
                        )
                        VALUES
                        (
                            @FromEmailID,
                            @Email,
                            @FinalSubject,
                            @FinalBody,
                            GETDATE(),
                            @EmailSentTypeID,
                            NULL,          -- RequirementID is NULL for Campaign 5
                            @UserID,
                            @CompanyID,
                            @UserTypeID
                        );

                    END -- IF @ActionType = 'SendEmail'

SkipSend_EmailOnlyUpdateState:

                    -- == 7. UPDATE STATE TO THE NEXT STEP ==
                    SET @NextStepID = IIF(@ConditionResult = 1, @NextStep_Success, @NextStep_Fail);

                    IF @NextStepID IS NOT NULL
                    BEGIN
                        SELECT @NextDelay_Days = ISNULL(NoOfDaysInterval, 0)
                        FROM dbo.AutomationCampaignSteps WITH (NOLOCK)
                        WHERE CampaignStepID = @NextStepID;

                        SET @NewActionDueDate = DATEADD(DAY, @NextDelay_Days, GETDATE());

                        UPDATE dbo.AutomationSingleSelectionCampaign
                        SET StepID      = @NextStepID,
                            UpdatedDate = GETDATE()
                        WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                        INSERT INTO dbo.AutomationMultipleSelectionCampaign
                            (SelectionCampaignID, StepID, UserID)
                        VALUES (@Current_SelectionCampaignID, @NextStepID, NULL);

                        UPDATE dbo.AutomationCampaignSelection
                        SET NextActionDueDate = @NewActionDueDate
                        WHERE SelectionCampaignID = @Current_SelectionCampaignID;
                    END
                    ELSE
                    BEGIN
                        -- No next step, campaign complete
                        UPDATE dbo.AutomationCampaignSelection
                        SET CampaignStatusID   = 0,
                            NextActionDueDate = NULL
                        WHERE SelectionCampaignID = @Current_SelectionCampaignID;
                    END
                END
                ELSE
                BEGIN
                    -- Pre-flight failed, deactivate campaign
                    UPDATE dbo.AutomationCampaignSelection
                    SET CampaignStatusID   = 0,
                        NextActionDueDate = NULL
                    WHERE SelectionCampaignID = @Current_SelectionCampaignID;
                END

                COMMIT TRANSACTION;
            END TRY
            BEGIN CATCH
                IF @@TRANCOUNT > 0
                    ROLLBACK TRANSACTION;

                EXEC dbo.uspErrorHandling;
                THROW;
            END CATCH;

            SET @CurrentRow = @CurrentRow + 1;
        END -- WHILE

        DROP TABLE #Queue;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        EXEC dbo.uspErrorHandling;
        THROW;
    END CATCH
END

GO




/* =============================================================================
   Stored Procedure : USP_Automation_Run_AfterSubmission
   Campaign        : 2 - After Submission
   Author          : Vinay Krishna
   Created On      : 05-Nov-2025
   Description     : Campaign runner for "After Submission" journey.
                     - Picks due rows from AutomationCampaignSelection
                     - Performs pre-flight checks (job + candidate status)
                     - Sends email using TenantTemplateTxn
                     - Updates campaign step and NextActionDueDate
   Version History :
     1.0 - Initial implementation
     1.1 - Added dynamic job recommendations (title-based) using
           dbo.Usp_Automation_BuildJobsTable and kept job-title / company-name
           replacements for all applicable templates.
   ============================================================================= */
CREATE PROCEDURE [dbo].[USP_Automation_Run_AfterSubmission]
    @BatchSize INT = 1000  -- Process in batches for performance
AS
BEGIN
    SET NOCOUNT ON;

    /* == 1. STATIC CONFIGURATION ========================================= */

    DECLARE @site_url NVARCHAR(255) =
    (
        SELECT TOP 1 KeyValue
        FROM dbo.AppConfig WITH (NOLOCK)
        WHERE KeyText = 'TalentArbor.SiteUrl'
    );

    DECLARE @link_login          NVARCHAR(255) = N'https://talentarbor.com/login';
    DECLARE @link_mail_image     NVARCHAR(255) = N'https://img.mailinblue.com/2276992/images/rnb/original/610050c975eca4758a5da658.png';
    DECLARE @link_facebook       NVARCHAR(255) = N'https://www.facebook.com/RangamInc/';
    DECLARE @link_twitter        NVARCHAR(255) = N'https://x.com/Rangam_inc';
    DECLARE @link_linkedin       NVARCHAR(255) = N'https://www.linkedin.com/company/rangam-inc/';
    DECLARE @link_instagram      NVARCHAR(255) = N'https://www.instagram.com/rangam_inc/';
    DECLARE @link_privacy_policy NVARCHAR(255) = N'https://talentarbor.com/privacy-policy';
    DECLARE @link_terms          NVARCHAR(255) = N'https://talentarbor.com/terms-of-use';
    DECLARE @link_contact        NVARCHAR(255) = N'https://talentarbor.com/contact-us';
    DECLARE @link_unsubscribe    NVARCHAR(255) = N'{{ unsubscribe }}';

    /* == 2. BUILD THE DUE QUEUE ========================================== */

    IF OBJECT_ID('tempdb..#Queue') IS NOT NULL
        DROP TABLE #Queue;

    CREATE TABLE #Queue
    (
        RowNum              INT IDENTITY(1,1) PRIMARY KEY,
        SelectionCampaignID INT,
        CandidateID         INT,
        RequirementID       INT,
        CurrentStepID       INT
    );

    INSERT INTO #Queue
    (
        SelectionCampaignID,
        CandidateID,
        RequirementID,
        CurrentStepID
    )
    SELECT TOP (@BatchSize)
        ACS.SelectionCampaignID,
        ACS.CandidateID,
        ACS.RequirementID,
        ASS.StepID
    FROM dbo.AutomationCampaignSelection        AS ACS WITH (NOLOCK)
    INNER JOIN dbo.AutomationSingleSelectionCampaign AS ASS WITH (NOLOCK)
        ON ACS.SelectionCampaignID = ASS.SelectionCampaignID
    WHERE ACS.CampaignID       = 2              -- Campaign 2
      AND ACS.CampaignStatusID = 1              -- Active
      AND ACS.NextActionDueDate <= GETDATE()    -- Due (or overdue)
    ORDER BY ACS.NextActionDueDate ASC;

    IF NOT EXISTS (SELECT 1 FROM #Queue)
    BEGIN
        DROP TABLE #Queue;
        RETURN;
    END

    /* == 3. MAIN LOOP ==================================================== */

    DECLARE @CurrentRow INT  = 1;
    DECLARE @MaxRow     INT  = (SELECT COUNT(*) FROM #Queue);
    DECLARE @Current_SelectionCampaignID INT;

    WHILE @CurrentRow <= @MaxRow
    BEGIN
        -- Per-row state
        DECLARE
            @CampaignID        INT = 2,
            @CandidateID       INT,
            @RequirementID     INT,
            @CurrentStepID     INT,
            @ActionType        NVARCHAR(50),
            @ConditionLogic    NVARCHAR(MAX),
            @TemplateId        INT,
            @NextStep_Success  INT,
            @NextStep_Fail     INT,
            @ConditionResult   BIT = 1,
            @NextStepID        INT,
            @NextDelay_Days    INT,
            @NewActionDueDate  DATETIME;

        SELECT
            @Current_SelectionCampaignID = SelectionCampaignID,
            @CandidateID                 = CandidateID,
            @RequirementID               = RequirementID,
            @CurrentStepID               = CurrentStepID
        FROM #Queue
        WHERE RowNum = @CurrentRow;

        BEGIN TRY
            BEGIN TRANSACTION;

            /* == 3.1 FETCH STEP INSTRUCTIONS ============================= */

            SELECT
                @ActionType       = ACS.ActionType,
                @ConditionLogic   = ACS.ConditionLogic,
                @TemplateId       = ACS.TenantTemplateTxnId,
                @NextStep_Success = ACS.NextStepID_Success,
                @NextStep_Fail    = ACS.NextStepID_Fail
            FROM dbo.AutomationCampaignSteps ACS WITH (NOLOCK)
            WHERE ACS.CampaignStepID = @CurrentStepID;

            /* == 4. PRE-FLIGHT CHECKS ==================================== */

            DECLARE @IsOkToProceed BIT = 1;

            -- Check 1: Is the job still active?
            WITH LatestStatus AS
            (
                SELECT TOP 1 SM.StatusName
                FROM dbo.RequirementStatusTxn RST WITH (NOLOCK)
                INNER JOIN dbo.StatusMaster SM WITH (NOLOCK)
                    ON RST.StatusID = SM.StatusID
                WHERE RST.RequirementID = @RequirementID
                ORDER BY RST.ModifiedStatusDate DESC
            )
            SELECT @IsOkToProceed = 0
            FROM LatestStatus
            WHERE StatusName NOT IN ('Open', 'Re-opened/Modified');

            -- Check 2: Is the candidate's latest action still "Submission" (3)?
            IF @IsOkToProceed = 1
            BEGIN
                DECLARE @LatestActionID INT;
                DECLARE @SelectionID    INT;

                SELECT TOP 1 @SelectionID = SelectionID
                FROM dbo.Selection WITH (NOLOCK)
                WHERE CandidateID   = @CandidateID
                  AND RequirementID = @RequirementID
                ORDER BY SelectionDate DESC;

                SELECT TOP 1 @LatestActionID = MS.ActionTaken
                FROM dbo.MultipleSelection MS WITH (NOLOCK)
                WHERE MS.SelectionID = @SelectionID
                ORDER BY MS.ActionTakenDate DESC,
                         MS.MultipleSelectionID DESC;

                IF @LatestActionID <> 3
                    SET @IsOkToProceed = 0;
            END

            /* == 5. WORKFLOW CONDITIONS ================================== */

            IF @ActionType = 'Condition'
            BEGIN
                -- Currently no condition logic defined for Campaign 2
                -- If needed later, parse @ConditionLogic here
                SET @ConditionResult = 0;
            END

            /* == 6. PERFORM ACTION (SEND EMAIL) ========================== */

            IF @IsOkToProceed = 1
            BEGIN
                IF @ActionType = 'SendEmail'
                BEGIN
                    /* ---- 6.1 Candidate & Template ---------------------- */

                    DECLARE
                        @FirstName      NVARCHAR(100),
                        @LastName       NVARCHAR(100),
                        @Email          NVARCHAR(255),
                        @EmailSub_Tpl   NVARCHAR(MAX),
                        @EmailBody_Tpl  NVARCHAR(MAX),
                        @TemplateTitle  NVARCHAR(255);

                    SELECT
                       -- @FirstName = FirstName,
						@FirstName = UPPER(LEFT(FirstName, 1)) + LOWER(SUBSTRING(FirstName, 2, LEN(FirstName))),
                        @LastName  = LastName,
                        @Email     = Email
                    FROM dbo.CandidateMaster WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID;

                    SELECT
                        @TemplateTitle = Title,
                        @EmailSub_Tpl  = Subject,
                        @EmailBody_Tpl = Body
                    FROM dbo.TenantTemplateTxn WITH (NOLOCK)
                    WHERE TenantTemplateTxnId = @TemplateId;

                    -- If no email, just move state ahead
                    IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = ''
                        GOTO UpdateStateOnly;

                    DECLARE
                        @FinalSubject NVARCHAR(MAX) = ISNULL(@EmailSub_Tpl,''),
                        @FinalBody    NVARCHAR(MAX) = ISNULL(@EmailBody_Tpl,'');

                    -- First-name replacement
                    SET @FinalSubject = REPLACE(@FinalSubject, '#first-name#', ISNULL(@FirstName,''));
                    SET @FinalBody    = REPLACE(@FinalBody,    '#first-name#', ISNULL(@FirstName,''));

                    /* ---- 6.2 Static link replacements ------------------ */

                    SET @FinalBody = REPLACE(@FinalBody, '#link-login#',          @link_login);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-mail-image#',     @link_mail_image);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-facebook#',       @link_facebook);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-twitter#',        @link_twitter);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-linkedin#',       @link_linkedin);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-instagram#',      @link_instagram);
                    SET @FinalBody = REPLACE(@FinalBody, '#site-url#',            @site_url);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-privacy-policy#', @link_privacy_policy);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-terms#',          @link_terms);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-contact#',        @link_contact);
                    SET @FinalBody = REPLACE(@FinalBody, '#link-unsubscribe#',    @link_unsubscribe);

                    /* ---- 6.3 Job-specific placeholders ----------------- */

                    DECLARE
                        @JobTitle   NVARCHAR(255),
                        @ClientName NVARCHAR(255);

                    SELECT
                        @JobTitle   = JT.JobTitleText,
                        @ClientName = CM.ClientName
                    FROM dbo.RequirementMaster RM WITH (NOLOCK)
                    INNER JOIN dbo.JobTitleMaster JT WITH (NOLOCK)
                        ON RM.JobTitleID = JT.JobTitleID
                    INNER JOIN dbo.ClientMaster CM WITH (NOLOCK)
                        ON RM.ClientID = CM.ClientID
                    WHERE RM.RequirementID = @RequirementID;

                    SET @FinalSubject = REPLACE(@FinalSubject, '#job-title#',   ISNULL(@JobTitle,''));
                    SET @FinalBody    = REPLACE(@FinalBody,    '#job-title#',   ISNULL(@JobTitle,''));
                    SET @FinalBody    = REPLACE(@FinalBody,    '#company-name#',ISNULL(@ClientName,''));

                    /* ---- 6.4 Title-based job recommendations ----------- */
                    -- Only these titles need #JobsTable#
                    --   "Candidate - Weekly Application Update"
                    --   "Engagement - Monthly Job Update"

                    IF @TemplateTitle IN ('Candidate - Weekly Application Update',
                                          'Engagement - Monthly Job Update')
                    BEGIN
                        DECLARE @JobsHTML   NVARCHAR(MAX),
                                @TotalJobs  INT;

                        EXEC dbo.Usp_Automation_BuildJobsTable
                             @MaxRows       = 3,
							 @CandidateID = @CandidateID,
                             @CompanyID = 1,
                             @JobsHtmlOut   = @JobsHTML OUTPUT,
                             @TotalCountOut = @TotalJobs OUTPUT;

                        SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', ISNULL(@JobsHTML,''));
                    END
                    ELSE
                    BEGIN
                        -- For templates that don't use #JobsTable#, just clean it out
                        SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', '');
                    END

                    /* ---- 6.5 Insert email into EmailToCandidate -------- */

                    DECLARE @FromEmailID INT =
                    (
                        SELECT TOP 1 FromEmailID
                        FROM dbo.FromEmailMaster WITH (NOLOCK)
                        WHERE Email LIKE '%staffing@rangam.com%'
                        ORDER BY FromEmailID
                    );

                    IF @FromEmailID IS NULL SET @FromEmailID = 1;

                    DECLARE @UserID INT = 1; -- System/automation user

                    INSERT INTO dbo.EmailToCandidate
                    (
                        FromEmailID,
                        EmailTo,
                        EmailSubject,
                        EmailBody,
                        EmailSentDate,
                        EmailSentTypeID,
                        UserTypeID,
                        UserID
                    )
                    VALUES
                    (
                        @FromEmailID,
                        @Email,
                        @FinalSubject,
                        @FinalBody,
                        GETDATE(),
                        4,      -- EmailSentTypeID (automation)
                        1,      -- UserTypeID (candidate)
                        @UserID
                    );
                END -- IF @ActionType = 'SendEmail'
            END -- IF @IsOkToProceed = 1
            ELSE
            BEGIN
                -- Pre-flight failed → stop journey for this candidate
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID = 0,
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                COMMIT TRANSACTION;
                GOTO NextLoopRow;
            END

            /* == 7. MOVE STATE TO NEXT STEP ============================== */

UpdateStateOnly:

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
                (
                    SelectionCampaignID,
                    StepID,
                    UserID
                )
                VALUES
                (
                    @Current_SelectionCampaignID,
                    @NextStepID,
                    NULL
                );

                UPDATE dbo.AutomationCampaignSelection
                SET NextActionDueDate = @NewActionDueDate
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END
            ELSE
            BEGIN
                -- Journey complete
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID = 0,
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END

            COMMIT TRANSACTION;

NextLoopRow:
            SET @CurrentRow = @CurrentRow + 1;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
                ROLLBACK TRANSACTION;

            -- Standard org-wide error handler
            EXEC dbo.uspErrorHandling;
            THROW;
        END CATCH;
    END -- WHILE

    DROP TABLE #Queue;
END

GO


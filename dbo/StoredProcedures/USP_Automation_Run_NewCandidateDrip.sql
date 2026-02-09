
/* =============================================================================
   Stored Procedure : USP_Automation_Run_NewCandidateDrip
   Campaign         : 1 - welcome email
   Author           : Vinay Krishna (Updated for Concurrency)
   Created On       : 05-Nov-2025
   Description      : Campaign runner for "welcome email" journey.
                      - Picks due rows from AutomationCampaignSelection
                      - Sends email using TenantTemplateTxn
                      - Updates campaign step and NextActionDueDate
                      - CONCURRENCY FIX: Uses UPDLOCK/READPAST and Atomic Update
                        to prevent duplicate emails when triggered simultaneously.
   
   Version History : 
   ============================================================================= */
CREATE PROCEDURE [dbo].[USP_Automation_Run_NewCandidateDrip]
    @BatchSize INT = 1000,
    @SpecificCandidateID INT = NULL  -- Added for Trigger Flow
AS
BEGIN
    SET NOCOUNT ON;

    /* --------- STATIC LINKS (PRESERVED) ------------------------------------ */
    DECLARE @site_url            NVARCHAR(255) = N'https://talentarbor.rangamgroup.com';
    DECLARE @link_login          NVARCHAR(255) = N'https://talentarbor.rangamgroup.com';
    DECLARE @link_mail_image     NVARCHAR(255) = N'https://talentarbor.com/mail-images';
    DECLARE @link_facebook       NVARCHAR(255) = N'https://www.facebook.com/rangam';
    DECLARE @link_twitter        NVARCHAR(255) = N'https://x.com/rangam';
    DECLARE @link_linkedin       NVARCHAR(255) = N'https://www.linkedin.com/company/rangam';
    DECLARE @link_instagram      NVARCHAR(255) = N'https://www.instagram.com/rangam_inc/';
    DECLARE @link_privacy_policy NVARCHAR(255) = N'https://talentarbor.rangamgroup.com/privacy-policy';
    DECLARE @link_terms          NVARCHAR(255) = N'https://talentarbor.rangamgroup.com/terms';
    DECLARE @link_contact        NVARCHAR(255) = N'https://talentarbor.rangamgroup.com/contact-us';
    DECLARE @link_unsubscribe    NVARCHAR(255) = N'{{ unsubscribe }}';
    DECLARE @link_profile        NVARCHAR(255) = N'https://talentarbor.rangamgroup.com/portal/home/member/login?ReturnUrl=job-seeker%2Fprofile';

    /* --------- 1) BUILD QUEUE (UPDATED FOR CONCURRENCY) ------------------- */
    IF OBJECT_ID('tempdb..#Queue') IS NOT NULL DROP TABLE #Queue;

    CREATE TABLE #Queue(
        RowNum INT IDENTITY(1,1) PRIMARY KEY,
        SelectionCampaignID INT,
        CandidateID INT,
        CurrentStepID INT
    );

    /* CONCURRENCY FIX:
       We perform an UPDATE on the selection table to "Reserve" the records 
       by pushing the DueDate forward by 60 minutes.
       We OUTPUT the selected IDs into #Queue in the same transaction.
       This prevents any other instance (Trigger or Scheduled) from picking the same row.
    */
    UPDATE TOP (@BatchSize) ACS
    SET ACS.NextActionDueDate = DATEADD(MINUTE, 60, GETDATE()) 
    OUTPUT 
        Inserted.SelectionCampaignID, 
        Inserted.CandidateID, 
        ASS.StepID
    INTO #Queue(SelectionCampaignID, CandidateID, CurrentStepID)
    FROM dbo.AutomationCampaignSelection ACS WITH (UPDLOCK, READPAST) -- Locked to prevent race conditions
    INNER JOIN dbo.AutomationSingleSelectionCampaign ASS WITH (NOLOCK)
        ON ACS.SelectionCampaignID = ASS.SelectionCampaignID
    WHERE ACS.CampaignID = 1
      AND ACS.CampaignStatusID = 1
      AND (
            -- If Triggered: Process ONLY the specific candidate
            (@SpecificCandidateID IS NOT NULL AND ACS.CandidateID = @SpecificCandidateID)
            OR 
            -- If Scheduled: Process anything that is Due
            (@SpecificCandidateID IS NULL AND ACS.NextActionDueDate <= GETDATE())
          );

    IF NOT EXISTS (SELECT 1 FROM #Queue)
    BEGIN 
        DROP TABLE #Queue; 
        RETURN; 
    END

    /* --------- MAIN LOOP (LOGIC PRESERVED) -------------------------------- */
    DECLARE @i INT = 1, @imax INT = (SELECT COUNT(*) FROM #Queue);

    WHILE @i <= @imax
    BEGIN
        DECLARE
            @SelID INT, @CandidateID INT, @StepID INT,
            @ActionType NVARCHAR(50), @ConditionLogic NVARCHAR(MAX),
            @TemplateId INT, @NextOk INT, @NextFail INT,
            @TemplateTitle NVARCHAR(255),
            @ConditionResult BIT = 1,
            @NextStepID INT, @NextDelay INT, @NewDue DATETIME;

        SELECT @SelID = SelectionCampaignID,
               @CandidateID = CandidateID,
               @StepID = CurrentStepID
        FROM #Queue WHERE RowNum = @i;

        BEGIN TRY
            BEGIN TRAN;

            /* --------- Fetch Step Info ----------------------------------------- */
            SELECT
                @ActionType = ACS.ActionType,
                @ConditionLogic = ACS.ConditionLogic,
                @TemplateId = ACS.TenantTemplateTxnId,
                @NextOk = ACS.NextStepID_Success,
                @NextFail = ACS.NextStepID_Fail
            FROM dbo.AutomationCampaignSteps ACS WITH (NOLOCK)
            WHERE ACS.CampaignStepID = @StepID;

            /* --------- Fetch Template Title ------------------------------------ */
            SELECT @TemplateTitle = Title
            FROM dbo.TenantTemplateTxn WITH (NOLOCK)
            WHERE TenantTemplateTxnId = @TemplateId;

            /* --------- 3) CONDITION ------------------------------------------- */
            IF @ActionType = 'Condition'
            BEGIN
                IF @ConditionLogic = 'ProfileIsComplete = TRUE'
                BEGIN
                    IF NOT EXISTS(SELECT 1 FROM dbo.CandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID)
                        SET @ConditionResult = 0;
                END
            END

            /* --------- 4) SEND EMAIL ----------------------------------------- */
            IF @ActionType = 'SendEmail'
            BEGIN
                DECLARE @FirstName NVARCHAR(100), @Email NVARCHAR(255);
                SELECT 
                
                @FirstName = UPPER(LEFT(FirstName, 1)) + LOWER(SUBSTRING(FirstName, 2, LEN(FirstName))),
                @Email = Email
                FROM dbo.CandidateMaster WITH (NOLOCK)
                WHERE CandidateID = @CandidateID;

                DECLARE @T_Sub NVARCHAR(MAX), @T_Body NVARCHAR(MAX);
                SELECT @T_Sub = Subject, @T_Body = Body
                FROM dbo.TenantTemplateTxn WITH (NOLOCK)
                WHERE TenantTemplateTxnId = @TemplateId;

                IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = '' GOTO UpdateState;

                DECLARE @FinalSubject NVARCHAR(MAX) = ISNULL(@T_Sub,'');
                DECLARE @FinalBody NVARCHAR(MAX)   = ISNULL(@T_Body,'');

                /* -------- Basic Replacements ---------------------------------- */
                SET @FinalSubject = REPLACE(@FinalSubject, '#first-name#', ISNULL(@FirstName,''));
                SET @FinalBody    = REPLACE(@FinalBody,    '#first-name#', ISNULL(@FirstName,''));

                /* -------- Static Links ---------------------------------------- */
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
                SET @FinalBody = REPLACE(@FinalBody, '#link-profile#',        @link_profile);

                /* ================================================================
                      TITLE-BASED JOB RECOMMENDATION TABLE
                    ================================================================ */
                IF @TemplateTitle IN ('Job Recommendation Alert', 'Engagement - Re-engage with Job Roles')
                BEGIN
                    DECLARE @JobsHTML NVARCHAR(MAX)='', @TotalJobs INT=0;

                    EXEC dbo.Usp_Automation_BuildJobsTable
                        @MaxRows = 3,
                        @CandidateID = @CandidateID,  -- <--- PASS THE CANDIDATE ID HERE
                        @CompanyID = 1,      -- <--- PASS THE COMPANY ID HERE
                        @JobsHtmlOut = @JobsHTML OUTPUT,
                        @TotalCountOut = @TotalJobs OUTPUT;

                    SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', ISNULL(@JobsHTML,''));
                END
                ELSE
                BEGIN
                    -- Remove #JobsTable# safely if present
                    SET @FinalBody = REPLACE(@FinalBody, '#JobsTable#', '');
                END

                /* -------- Insert Email ---------------------------------------- */
                DECLARE @FromEmailID INT =
                (
                    SELECT TOP 1 FromEmailID
                    FROM dbo.FromEmailMaster
                    WHERE Email LIKE '%staffing@rangam.com%'
                    ORDER BY FromEmailID
                );

                IF @FromEmailID IS NULL SET @FromEmailID = 1;

                INSERT INTO dbo.EmailToCandidate
                (
                    FromEmailID, EmailTo, EmailSubject, EmailBody,
                    EmailSentDate, EmailSentTypeID, RequirementID,
                    UserID, CompanyID, UserTypeID, IsSecureEmail
                )
                VALUES
                (
                    @FromEmailID, @Email, @FinalSubject, @FinalBody,
                    GETDATE(), 4, NULL,
                    1, 1, 2, 0
                );

                DECLARE @NewEmailID INT = SCOPE_IDENTITY();
                IF @NewEmailID > 0
                BEGIN
                    INSERT INTO dbo.EmailToCandidateTenantTemplateTxn
                    (EmailToCandidateID, TenantTemplateTxnID)
                    VALUES (@NewEmailID, @TemplateId);
                END
            END -- SendEmail

UpdateState:
            /* -------- 5) MOVE STATE ---------------------------------------- */
            SET @NextStepID = IIF(@ConditionResult = 1, @NextOk, @NextFail);

            IF @NextStepID IS NOT NULL
            BEGIN
                SELECT @NextDelay = ISNULL(NoOfDaysInterval,0)
                FROM dbo.AutomationCampaignSteps WITH (NOLOCK)
                WHERE CampaignStepID = @NextStepID;

                SET @NewDue = DATEADD(DAY,@NextDelay,GETDATE());

                UPDATE dbo.AutomationSingleSelectionCampaign
                SET StepID = @NextStepID, UpdatedDate = GETDATE()
                WHERE SelectionCampaignID = @SelID;

                INSERT INTO dbo.AutomationMultipleSelectionCampaign
                    (SelectionCampaignID, StepID, UserID)
                VALUES (@SelID, @NextStepID, NULL);

                -- NOTE: We already pushed the date +60 mins in the initial Queue UPDATE.
                -- Now we overwrite that with the REAL calculated due date for the next step.
                UPDATE dbo.AutomationCampaignSelection
                SET NextActionDueDate = @NewDue
                WHERE SelectionCampaignID = @SelID;
            END
            ELSE
            BEGIN
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID = 0,
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @SelID;
            END

            COMMIT;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK;
            EXEC dbo.uspErrorHandling;
            THROW;
        END CATCH;

        SET @i = @i + 1;
    END

    DROP TABLE #Queue;
END

GO


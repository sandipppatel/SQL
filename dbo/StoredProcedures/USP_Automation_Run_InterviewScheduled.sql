

/* =============================================================================

   Stored Procedure : USP_Automation_Run_InterviewScheduled

   Campaign        : 3 - Interview Scheduled

   Author          : Vinay Krishna

   Created On      : 05-Nov-2025

   Description     : Campaign runner for "Interview Scheduled" journey.

                     - Picks due rows from AutomationCampaignSelection

                     - Performs pre-flight checks:

                         * Job still Open/Re-opened

                         * Candidate not already Hired

                         * Interview still scheduled & in future

                     - Sends interview-related email using TenantTemplateTxn

                     - Updates campaign step and NextActionDueDate

   Version History :

     1.0 - Initial implementation

     1.1 - Added interview date-based scheduling logic for next steps

     1.2 - Simplified interview placeholders, removed timezone & unused tables,

           switched to direct EmailToCandidate insert (no CaseManagement SP).

     1.3 - Pull recruiter phone/Email from RequirementAssignTxn + UserMaster.WorkPhone + UserMaster.UserEmail

1.4 - if the interview is very near then it will skip the steps based on caculated duedate

   ============================================================================= */


CREATE PROCEDURE [dbo].[USP_Automation_Run_InterviewScheduled]
    @BatchSize INT = 1000   -- Process in batches for performance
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

    DECLARE @link_login           NVARCHAR(255) = N'https://talentarbor.com/login';
    DECLARE @link_mail_image      NVARCHAR(255) = N'https://img.mailinblue.com/2276992/images/rnb/original/610050c975eca4758a5da658.png';
    DECLARE @link_facebook        NVARCHAR(255) = N'https://www.facebook.com/RangamInc/';
    DECLARE @link_twitter         NVARCHAR(255) = N'https://x.com/Rangam_inc';
    DECLARE @link_linkedin        NVARCHAR(255) = N'https://www.linkedin.com/company/rangam-inc/';
    DECLARE @link_instagram       NVARCHAR(255) = N'https://www.instagram.com/rangam_inc/';
    DECLARE @link_privacy_policy NVARCHAR(255) = N'https://talentarbor.com/privacy-policy';
    DECLARE @link_terms           NVARCHAR(255) = N'https://talentarbor.com/terms-of-use';
    DECLARE @link_contact         NVARCHAR(255) = N'https://talentarbor.com/contact-us';
    DECLARE @link_unsubscribe_base NVARCHAR(255) = N'https://staging.talentarbor.com/manage-preference?token=';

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
    FROM dbo.AutomationCampaignSelection AS ACS WITH (NOLOCK)
    INNER JOIN dbo.AutomationSingleSelectionCampaign AS ASS WITH (NOLOCK)
        ON ACS.SelectionCampaignID = ASS.SelectionCampaignID
    WHERE ACS.CampaignID        = 3                -- Campaign 3: Interview Scheduled
      AND ACS.CampaignStatusID = 1                 -- Active
      AND ACS.NextActionDueDate <= GETDATE()       -- Due (or overdue)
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
            @CampaignID         INT = 3,
            @CandidateID        INT,
            @RequirementID      INT,
            @CurrentStepID      INT,
            @ActionType         NVARCHAR(50),
            @ConditionLogic     NVARCHAR(MAX),
            @TemplateId         INT,
            @NextStep_Success   INT,
            @NextStep_Fail      INT,
            @ConditionResult    BIT = 1,
            @NextStepID         INT,
            @NextDelay_Days     INT,
            @NewActionDueDate   DATETIME,
            @NextStepNumber     INT,
            @InterviewDate_Calc DATETIME,
            @BaseDate           DATE;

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
            ;WITH LatestStatus AS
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

            -- Check 2: Has the candidate been hired for this role?
            IF @IsOkToProceed = 1
               AND EXISTS
               (
                    SELECT 1
                    FROM dbo.Selection s WITH (NOLOCK)
                    INNER JOIN dbo.MultipleSelection ms WITH (NOLOCK)
                        ON s.SelectionID = ms.SelectionID
                    INNER JOIN dbo.OfferAcceptedTxn oat WITH (NOLOCK)
                        ON ms.MultipleSelectionID = oat.MultipleSelectionID
                    INNER JOIN dbo.OfferAcceptedMaster oam WITH (NOLOCK)
                        ON oat.OfferAcceptedID = oam.OfferAcceptedID
                    WHERE s.CandidateID   = @CandidateID
                      AND s.RequirementID = @RequirementID
                      AND oam.HiringStatusID = 2   -- Hired
               )
            BEGIN
                SET @IsOkToProceed = 0;
            END

            -- Check 3: Is there still an upcoming scheduled interview?
            IF @IsOkToProceed = 1
               AND NOT EXISTS
               (
                    SELECT 1
                    FROM dbo.Selection S WITH (NOLOCK)
                    INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK)
                        ON S.SelectionID = MS.SelectionID
                    INNER JOIN dbo.InterviewTXN ITXN WITH (NOLOCK)
                        ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
                    INNER JOIN dbo.InterviewDetail ID WITH (NOLOCK)
                        ON ITXN.InterviewID = ID.InterviewID
                    WHERE S.CandidateID   = @CandidateID
                      AND S.RequirementID = @RequirementID
                      AND ID.InterviewResultID   = 11        -- Interview Scheduled
                      AND ID.InterviewDateTime >  GETDATE() -- In future
               )
            BEGIN
                SET @IsOkToProceed = 0;
            END

            /* == 5. WORKFLOW CONDITIONS (NOT USED BUT KEPT FOR FUTURE) === */

            IF @ActionType = 'Condition'
            BEGIN
                -- Currently no condition logic defined for Campaign 3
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
                        @EmailBody_Tpl  NVARCHAR(MAX);

                    SELECT
                        --@FirstName = FirstName,
						@FirstName = UPPER(LEFT(FirstName, 1)) + LOWER(SUBSTRING(FirstName, 2, LEN(FirstName))),
                        @LastName  = LastName,
                        @Email     = Email
                    FROM dbo.CandidateMaster WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID;

                    SELECT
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
                    
                    DECLARE
                        @Token       UNIQUEIDENTIFIER,
                        @TokenStr    VARCHAR(36),
                        @UnsubUrl    NVARCHAR(500);
                    SET @Token = NEWID();
                    
                    EXEC dbo.Usp_Generate_LoginToken
                        @TableName      = 'CandidateMaster',
                        @Token          = @Token,
                        @FromPlatformId = 2,
                        @ToPlatformId   = 3,
                        @IdentityKey    = @CandidateID;
                        
                    SET @TokenStr = CONVERT(VARCHAR(36), @Token);
                    SET @UnsubUrl = @link_unsubscribe_base + @TokenStr;
                    SET @FinalBody = REPLACE(@FinalBody, '#link-unsubscribe#', @UnsubUrl);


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
                    SET @FinalSubject = REPLACE(@FinalSubject, '#company-name#', ISNULL(@ClientName,''));
                    SET @FinalBody    = REPLACE(@FinalBody,    '#job-title#',   ISNULL(@JobTitle,''));
                    SET @FinalBody    = REPLACE(@FinalBody,    '#company-name#',ISNULL(@ClientName,''));

                    /* ---- 6.4 Interview-specific placeholders ----------- */

                    DECLARE
                        @InterviewDateTime   DATETIME,
                        @LocationLink        NVARCHAR(1000),
                        @InterviewFormat     NVARCHAR(100),
                        @RecruiterPhone      NVARCHAR(100),
                        @RecruiterPhoneRaw   NVARCHAR(100),
                        @RecruiterEmail      NVARCHAR(255),
                        @HasVideo            BIT,
                        @HasMaps             BIT,
                        @HasAddress          BIT;

                    SELECT TOP 1
                        @InterviewDateTime = ID.InterviewDateTime,
                        @HasVideo          = CASE WHEN ID.VideoLinks    IS NOT NULL AND LTRIM(RTRIM(ID.VideoLinks))    <> '' THEN 1 ELSE 0 END,
                        @HasMaps           = CASE WHEN ID.GoogleMapsUrl IS NOT NULL AND LTRIM(RTRIM(ID.GoogleMapsUrl)) <> '' THEN 1 ELSE 0 END,
                        @HasAddress        = CASE WHEN A.Address1       IS NOT NULL AND LTRIM(RTRIM(A.Address1))       <> '' THEN 1 ELSE 0 END,
                        @LocationLink      = COALESCE(ID.VideoLinks, ID.GoogleMapsUrl, A.Address1)
                    FROM dbo.Selection S          WITH (NOLOCK)
                    INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK)
                        ON S.SelectionID = MS.SelectionID
                    INNER JOIN dbo.InterviewTXN ITXN WITH (NOLOCK)
                        ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
                    INNER JOIN dbo.InterviewDetail ID WITH (NOLOCK)
                        ON ITXN.InterviewID = ID.InterviewID
                    LEFT JOIN dbo.AddressMaster A WITH (NOLOCK)
                        ON ID.AddressID = A.AddressID
                    WHERE S.CandidateID       = @CandidateID
                      AND S.RequirementID     = @RequirementID
                      AND ID.InterviewResultID = 11                  -- Interview Scheduled
                      AND ID.InterviewDateTime >  GETDATE()
                    ORDER BY ID.InterviewDateTime ASC;

                    /* == 6.1a TIMING VALIDATION (SELF-CORRECTION) == */
                    -- Check if the interview was Postponed and we are running too early.
            
                    DECLARE @CalculatedSendTime DATETIME;
                    DECLARE @StepNum INT;

                    SELECT @StepNum = StepNumber 
                    FROM dbo.AutomationCampaignSteps 
                    WHERE CampaignStepID = @CurrentStepID;

                    -- Calculate when this specific step *should* be sent based on the NEW live date
                    IF @StepNum = 2 SET @CalculatedSendTime = DATEADD(HOUR, 8, CAST(DATEADD(DAY, -2, @InterviewDateTime) AS DATETIME)); -- 2 Days before
                    IF @StepNum = 3 SET @CalculatedSendTime = DATEADD(HOUR, -24, @InterviewDateTime); -- 24 Hours before
                    IF @StepNum = 4 SET @CalculatedSendTime = DATEADD(HOUR, 8, CAST(@InterviewDateTime AS DATETIME)); -- Same day

                    -- If the calculated time is in the future (more than 1 hour away), 
                    -- it means the interview was postponed.
                    -- SNOOZE this email. Don't send it yet.
                    IF @CalculatedSendTime > DATEADD(HOUR, 1, GETDATE())
                    BEGIN
                        UPDATE dbo.AutomationCampaignSelection
                        SET NextActionDueDate = @CalculatedSendTime
                        WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                        COMMIT TRANSACTION;
                        GOTO NextLoopRow; -- Skip to next candidate, don't send email
                    END

                    -- Recruiter details (Phone & Email) from RequirementAssignTxn + UserMaster
                    SELECT TOP 1
                        @RecruiterPhoneRaw = UM.WorkPhone,
                        @RecruiterEmail    = UM.UserEmail
                    FROM dbo.RequirementAssignTxn RAT WITH (NOLOCK)
                    INNER JOIN dbo.UserMaster UM WITH (NOLOCK)
                        ON RAT.UserID = UM.UserID
                    WHERE RAT.RequirementID = @RequirementID
                      AND ISNULL(RAT.IsRequirementAssignedActive, 1) = 1
                    ORDER BY
                        ISNULL(RAT.IsPrimary, 0) DESC,
                        RAT.RequirementAssignDate DESC;

                    -- Logic: Try Phone -> Try Email -> Final Fallback
                    IF @RecruiterPhoneRaw IS NOT NULL AND LTRIM(RTRIM(@RecruiterPhoneRaw)) <> ''
                    BEGIN
                        SET @RecruiterPhone = @RecruiterPhoneRaw;
                    END
                    ELSE IF @RecruiterEmail IS NOT NULL AND LTRIM(RTRIM(@RecruiterEmail)) <> ''
                    BEGIN
                        SET @RecruiterPhone = @RecruiterEmail;
                    END
                    ELSE
                    BEGIN
                        SET @RecruiterPhone = 'staffing@rangam.com';
                    END

                    -- Derive a simple format
                    SET @InterviewFormat =
                        CASE
                            WHEN @HasVideo = 1 THEN 'Virtual interview'
                            WHEN @HasMaps = 1 OR @HasAddress = 1 THEN 'In-person interview'
                            ELSE 'Interview'
                        END;

                    -- Apply replacements
                    IF @InterviewDateTime IS NOT NULL
                    BEGIN
                        SET @FinalBody = REPLACE(
                                                @FinalBody,
                                                '#interview-date#',
                                                CONVERT(VARCHAR(50), @InterviewDateTime, 107)
                                            );

                        SET @FinalBody = REPLACE(
                                                @FinalBody,
                                                '#interview-time#',
                                                FORMAT(@InterviewDateTime, 'hh:mm tt')
                                            );
                    END
                    ELSE
                    BEGIN
                        SET @FinalBody = REPLACE(@FinalBody, '#interview-date#', 'TBD');
                        SET @FinalBody = REPLACE(@FinalBody, '#interview-time#', 'TBD');
                    END

                    SET @FinalBody = REPLACE(
                                            @FinalBody,
                                            '#interview-format#',
                                            ISNULL(@InterviewFormat, 'Interview')
                                       );

                    SET @FinalBody = REPLACE(
                                            @FinalBody,
                                            '#interview-location-link#',
                                            ISNULL(@LocationLink, 'Details coming soon')
                                       );

                    SET @FinalBody = REPLACE(
                                            @FinalBody,
                                            '#recruiter-phone#',
                                            ISNULL(@RecruiterPhone, '')
                                       );

                    /* ---- 6.5 Insert email into EmailToCandidate -------- */

                    DECLARE @FromEmailID INT =
                    (
                        SELECT TOP 1 FromEmailID
                        FROM dbo.FromEmailMaster WITH (NOLOCK)
                        WHERE Email LIKE '%staffing@rangam.com%'
                        ORDER BY FromEmailID
                    );

                    IF @FromEmailID IS NULL
                        SET @FromEmailID = 1;  -- Fallback

                    DECLARE @UserID INT = 1;  -- System / automation user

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
                SET CampaignStatusID    = 0,
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                COMMIT TRANSACTION;
                GOTO NextLoopRow;
            END

            /* == 7. MOVE STATE TO NEXT STEP (WITH SMART SKIP LOGIC) == */
UpdateStateOnly: 

            -- 1. Get the natural next step from the table config
            SET @NextStepID = IIF(@ConditionResult = 1, @NextStep_Success, @NextStep_Fail);

            -- 2. Define the target Interview Date for calculations
            SELECT TOP 1 @InterviewDate_Calc = ID.InterviewDateTime
            FROM dbo.Selection S WITH (NOLOCK)
            INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID 
            INNER JOIN dbo.InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
            INNER JOIN dbo.InterviewDetail ID WITH (NOLOCK) ON ITXN.InterviewID = ID.InterviewID
            WHERE S.CandidateID = @CandidateID
              AND S.RequirementID = @RequirementID
              AND ID.InterviewResultID = 11 -- Scheduled
              AND ID.InterviewDateTime > GETDATE() -- Ensure we get the future one
            ORDER BY ID.InterviewDateTime ASC;

            -- 3. Loop until we find a valid future step or run out of steps
            DECLARE @IsDateValid BIT = 0;
            
            WHILE @NextStepID IS NOT NULL AND @IsDateValid = 0
            BEGIN
                -- Get Step details
                SELECT @NextStepNumber = StepNumber,
                       @NextDelay_Days = ISNULL(NoOfDaysInterval, 0),
                       @NextStep_Success = NextStepID_Success -- Prepare for potential skip
                FROM dbo.AutomationCampaignSteps WITH (NOLOCK)
                WHERE CampaignStepID = @NextStepID;

                -- A. Default Calculation (Simple delay)
                SET @NewActionDueDate = DATEADD(DAY, @NextDelay_Days, GETDATE());

                -- B. Override with Interview Specific Logic (Hardcoded per project reqs)
                IF @InterviewDate_Calc IS NOT NULL
                BEGIN
                    -- Step 2: 2 days before interview, at 08:00
                    IF @NextStepNumber = 2 
                    BEGIN 
                        SET @BaseDate = CONVERT(DATE, DATEADD(DAY, -2, @InterviewDate_Calc)); 
                        SET @NewActionDueDate = DATEADD(HOUR, 8, CAST(@BaseDate AS DATETIME)); 
                    END

                    -- Step 3: 24 hours before interview
                    IF @NextStepNumber = 3 
                    BEGIN
                        SET @NewActionDueDate = DATEADD(HOUR, -24, @InterviewDate_Calc);
                    END

                    -- Step 4: Day of interview, at 08:00
                    IF @NextStepNumber = 4 
                    BEGIN
                        SET @BaseDate = CONVERT(DATE, @InterviewDate_Calc);
                        SET @NewActionDueDate = DATEADD(HOUR, 8, CAST(@BaseDate AS DATETIME));
                    END
                END

                -- 4. VALIDATION CHECK: Is this due date in the past?
                -- Allow a 1-hour buffer. If it was due 30 mins ago, send it now. 
                -- If it was due yesterday, SKIP IT.
                -- Note: Only skip the steps that are strictly time-bound (2, 3, 4).
                IF @NewActionDueDate < DATEADD(HOUR, -1, GETDATE()) AND @NextStepNumber IN (2, 3, 4)
                BEGIN
                    -- Logic: The calculated date is in the past. This step is obsolete.
                    -- Skip to the next success step immediately.
                    SET @NextStepID = @NextStep_Success;
                    -- The loop will repeat, calculating dates for this new step
                END
                ELSE
                BEGIN
                    -- The date is in the future (or very recent), so it's valid.
                    SET @IsDateValid = 1;
                END
            END

            -- 5. Final Update
            IF @NextStepID IS NOT NULL
            BEGIN
                -- Persist state
                UPDATE dbo.AutomationSingleSelectionCampaign
                SET StepID      = @NextStepID,
                    UpdatedDate = GETDATE() 
                WHERE SelectionCampaignID = @Current_SelectionCampaignID; 

                INSERT INTO dbo.AutomationMultipleSelectionCampaign
                (SelectionCampaignID, StepID, UserID, CreatedDate)
                VALUES
                (@Current_SelectionCampaignID, @NextStepID, NULL, GETDATE());

                UPDATE dbo.AutomationCampaignSelection
                SET NextActionDueDate = @NewActionDueDate
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END
            ELSE 
            BEGIN 
                -- Journey complete or skipped to end
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID    = 0,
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

            EXEC dbo.uspErrorHandling;
            THROW;
        END CATCH; 
    END -- WHILE 

    DROP TABLE #Queue; 
END

GO


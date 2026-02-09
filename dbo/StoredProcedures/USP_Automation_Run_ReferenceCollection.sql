

-- =============================================================================
-- Main Stored Procedure: USP_Automation_Run_ReferenceCollection
-- =============================================================================
CREATE   PROCEDURE [dbo].[USP_Automation_Run_ReferenceCollection]
    -- ==================================================================
    -- Author:        vinay krishna
    -- Created ON:    05-Nov-2025
    -- Description:   "Campaign Runner" for Campaign 4 (Reference Collection).
    --                This SP finds and processes all due steps for this
    --                campaign, sending reminders until references are submitted.
    -- Version:       1.1 - Replaced central notification SP with direct
    --                       insert into EmailToCandidate.
    -- ==================================================================
    @BatchSize INT = 1000 -- Process in batches of 1000 for performance
AS
BEGIN
    SET NOCOUNT ON;

    -- == 1. GET STATIC CONFIGURATION FROM AppConfig ==
    DECLARE @site_url NVARCHAR(255) = (
        SELECT TOP 1 KeyValue
        FROM dbo.AppConfig WITH (NOLOCK)
        WHERE KeyText = 'TalentArbor.SiteUrl'
    );

    DECLARE @link_login          NVARCHAR(255) = 'https://talentarbor.com/login'; -- TODO: Move to AppConfig
    DECLARE @link_mail_image     NVARCHAR(255) = 'https://img.mailinblue.com/2276992/images/rnb/original/610050c975eca4758a5da658.png';
    DECLARE @link_facebook       NVARCHAR(255) = 'https://www.facebook.com/RangamInc/';
    DECLARE @link_twitter        NVARCHAR(255) = 'https://x.com/Rangam_inc';
    DECLARE @link_linkedin       NVARCHAR(255) = 'https://www.linkedin.com/company/rangam-inc/';
    DECLARE @link_instagram      NVARCHAR(255) = 'https://www.instagram.com/rangam_inc/';
    DECLARE @link_privacy_policy NVARCHAR(255) = 'https://talentarbor.com/privacy-policy';
    DECLARE @link_terms          NVARCHAR(255) = 'https://talentarbor.com/terms-of-use';
    DECLARE @link_contact        NVARCHAR(255) = 'https://talentarbor.com/contact-us';
    DECLARE @link_unsubscribe    NVARCHAR(255) = '{{ unsubscribe }}';
    DECLARE @link_SubmitReferences NVARCHAR(1000) = 'https://staging.talentarbor.com/Candidate/GetRequestReferences/CfDJ8E0HbmLgo89JknIU2FfF8DO-Y2kdH2kX9ypYt34q6pm_Jh3YM-1B77vpAUq4sB7Hbvew6mmJa8WNOeh8TwAFcD9Oe12wIr8DWHpvs3tVeiGV9kx4u4Pk1y4-Bg1gaSH5zmnODf23JAcoCSu0-YTFV8uCBGX1h3N6QuoiM5U5FprA/CfDJ8E0HbmLgo89JknIU2FfF8DPyXxjNNW5RzlqKWv_nc6m02FN69WuIxODluyZmMpa2XrdntmaAMEkq2Zkl6deFC2-UoiAsSEN1b9CMTSlKcNa1902gBrwRRI5JXPQ5hH7vPovqWhPek_ZAUTrTdkFqaio1klsx1Wps5cSbKEXNElr5/CfDJ8E0HbmLgo89JknIU2FfF8DPUNTLAr25m4zTwUUt_PqYmAxoOJVW1zE7hOj2a0ZS_l7vnu883cNbO3TfEXCjKxBGnqI5cvoHUjaqFDrFOmbD59jmdY1MMucvt_comQPmSZCcIq95NzIDYiLtA39tGcC9485K72GYx4jhTUulHfmeh';

    -- == 2. GET THE BATCH TO PROCESS ==
    IF OBJECT_ID('tempdb..#Queue') IS NOT NULL
        DROP TABLE #Queue;

    CREATE TABLE #Queue (
        RowNum              INT IDENTITY(1,1) PRIMARY KEY,
        SelectionCampaignID INT,
        CandidateID         INT,
        RequirementID       INT,
        CurrentStepID       INT
    );

    INSERT INTO #Queue (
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
    WHERE
        ACS.CampaignID       = 4  -- Campaign 4
        AND ACS.CampaignStatusID = 1
        AND ACS.NextActionDueDate <= GETDATE()
    ORDER BY
        ACS.NextActionDueDate ASC;

    IF NOT EXISTS (SELECT 1 FROM #Queue)
    BEGIN
        DROP TABLE #Queue;
        RETURN;
    END;

    -- == 3. LOOP THROUGH THE BATCH ==
    DECLARE @CurrentRow INT = 1;
    DECLARE @MaxRow     INT = (SELECT COUNT(*) FROM #Queue);
    DECLARE @Current_SelectionCampaignID INT;

    WHILE @CurrentRow <= @MaxRow
    BEGIN
        -- Per-row variables
        DECLARE
            @CampaignID        INT = 4,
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

            -- 3.1 Step instructions
            SELECT
                @ActionType       = ACS.ActionType,
                @ConditionLogic   = ACS.ConditionLogic,
                @TemplateId       = ACS.TenantTemplateTxnId,
                @NextStep_Success = ACS.NextStepID_Success,
                @NextStep_Fail    = ACS.NextStepID_Fail
            FROM dbo.AutomationCampaignSteps ACS WITH (NOLOCK)
            WHERE ACS.CampaignStepID = @CurrentStepID;

            -- == 4. PRE-FLIGHT CHECKS ==
            DECLARE @IsOkToProceed BIT = 1;

            -- Check 1: job status
            ;WITH LatestStatus AS (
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

            -- Check 2: candidate already hired?
            IF @IsOkToProceed = 1
               AND EXISTS (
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
                      AND oam.HiringStatusID = 2
               )
            BEGIN
                SET @IsOkToProceed = 0;
            END;

            -- Check 3: references already submitted?
            IF @IsOkToProceed = 1
               AND EXISTS (
                    SELECT 1
                    FROM dbo.CandidateReference WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID
                      AND IsRefChecked = 1
               )
            BEGIN
                SET @IsOkToProceed = 0;
            END;

            -- == 5. CONDITIONS (none for this campaign, but keep shape) ==
            IF @ActionType = 'Condition'
            BEGIN
                SET @ConditionResult = 0;
            END;

            -- == 6. PERFORM ACTION (SEND EMAIL) ==
            IF @IsOkToProceed = 1
            BEGIN
                IF @ActionType = 'SendEmail'
                BEGIN
                    -- 6.1 Candidate info & template
                    DECLARE
                        @FirstName            NVARCHAR(100),
                        @LastName             NVARCHAR(100),
                        @Email                NVARCHAR(255),
                        @EmailSubject_Template NVARCHAR(MAX),
                        @EmailBody_Template    NVARCHAR(MAX),
                        @FinalSubject          NVARCHAR(MAX),
                        @FinalBody             NVARCHAR(MAX);

                    SELECT
                        --@FirstName = FirstName,
						@FirstName = UPPER(LEFT(FirstName, 1)) + LOWER(SUBSTRING(FirstName, 2, LEN(FirstName))),
                        @LastName  = LastName,
                        @Email     = Email
                    FROM dbo.CandidateMaster WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID;

                    SELECT
                        @EmailSubject_Template = Subject,
                        @EmailBody_Template    = Body
                    FROM dbo.TenantTemplateTxn WITH (NOLOCK)
                    WHERE TenantTemplateTxnId = @TemplateId;

                    -- If no email, skip sending but still move state
                    IF @Email IS NOT NULL AND LTRIM(RTRIM(@Email)) <> ''
                    BEGIN
                        SET @FinalSubject = ISNULL(@EmailSubject_Template,'');
                        SET @FinalBody    = ISNULL(@EmailBody_Template,'');

                        -- Common placeholder
                        SET @FinalSubject = REPLACE(@FinalSubject, '#first-name#', ISNULL(@FirstName,''));
                        SET @FinalBody    = REPLACE(@FinalBody,    '#first-name#', ISNULL(@FirstName,''));

                        -- Static links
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
                        SET @FinalBody = REPLACE(@FinalBody, '#SubmitReferences#',    @link_SubmitReferences);

                        -- 6.2 Job placeholders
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

                        -- 6.3 Deadline (#specific-deadline# = 7 days from campaign start)
                        DECLARE
                            @CampaignStartDate_Ref DATETIME,
                            @DeadlineDate          VARCHAR(10);

                        SELECT
                            @CampaignStartDate_Ref = CreatedDate
                        FROM dbo.AutomationCampaignSelection WITH (NOLOCK)
                        WHERE SelectionCampaignID = @Current_SelectionCampaignID;

                        SET @DeadlineDate = CONVERT(VARCHAR(10), DATEADD(DAY, 7, @CampaignStartDate_Ref), 101); -- MM/dd/yyyy

                        SET @FinalBody = REPLACE(@FinalBody, '#specific-deadline#', ISNULL(@DeadlineDate,''));

                        -- 6.4 Insert into EmailToCandidate (NO central notification SP)
                        DECLARE @FromEmailID INT =
                        (
                            SELECT TOP 1 FromEmailID
                            FROM dbo.FromEmailMaster WITH (NOLOCK)
                            WHERE Email LIKE '%staffing@rangam.com%'
                            ORDER BY FromEmailID
                        );

                        IF @FromEmailID IS NULL SET @FromEmailID = 1;

                        DECLARE @SystemUserID INT = 1; -- System/automation user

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
                            @SystemUserID
                        );
                    END; -- IF @Email not null/blank
                END; -- IF @ActionType = 'SendEmail'

                -- == 7. UPDATE STATE TO NEXT STEP ==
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
                    -- No next step → complete campaign
                    UPDATE dbo.AutomationCampaignSelection
                    SET CampaignStatusID   = 0,
                        NextActionDueDate = NULL
                    WHERE SelectionCampaignID = @Current_SelectionCampaignID;
                END;
            END
            ELSE
            BEGIN
                -- Pre-flight failed → deactivate
                UPDATE dbo.AutomationCampaignSelection
                SET CampaignStatusID   = 0,
                    NextActionDueDate = NULL
                WHERE SelectionCampaignID = @Current_SelectionCampaignID;
            END;

            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
                ROLLBACK TRANSACTION;

            EXEC dbo.uspErrorHandling;
            THROW;
        END CATCH;

        SET @CurrentRow = @CurrentRow + 1;
    END; -- WHILE

    DROP TABLE #Queue;
END;

GO


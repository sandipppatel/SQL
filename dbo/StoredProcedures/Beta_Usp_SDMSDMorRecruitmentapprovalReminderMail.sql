
CREATE PROCEDURE [dbo].[Beta_Usp_SDMSDMorRecruitmentapprovalReminderMail]  
-- ===============================================  
-- Author  : Srishti Gaur  
-- Create date : 08-Jan-2025  
-- Description : CABID:11049  
-- ================================================  
AS  
BEGIN  
    BEGIN TRY  
        -- Declare variables  
        DECLARE @SelectionID INT,  
                @RequirementID INT,  
                @CandidateID INT,  
                @UserID INT,  
                @EmailToID varchar(200),  
                @EmailBodyCandidate VARCHAR(MAX),  
                @EmailSubjects VARCHAR(50),  
                @PageLink VARCHAR(255),  
                @RangamCareerSiteUrl VARCHAR(255),  
                @CurrentUserEmail VARCHAR(255),  
                @Ext VARCHAR(5),  
                @CurrentUserName VARCHAR(255),  
                @CompanyID TINYINT= 1;  
  
        -- Temporary table with row numbers  
        CREATE TABLE #TempNotificationData (  
            RowNum INT IDENTITY(1, 1),  
            SelectionID INT,  
            RequirementID INT,  
            CandidateID INT,  
            UserID INT,  
            EmailToID varchar(200),
			SDMName varchar(200)
        );  
  
        -- Fetch and filter records based on IsSDMValidation = 0 and time interval  
        INSERT INTO #TempNotificationData (SelectionID, RequirementID, CandidateID, UserID, EmailToID , SDMName)  
		SELECT  
    u.SelectionId,  
    s.RequirementID,  
    s.CandidateID,  
    u.SenderID AS UserID,  
    u.ReceiverEmail AS EmailToID,  
    u.DisplayReceiverName AS SDMName
FROM (  
    SELECT   
        SelectionId,   
        SenderID,   
        ReceiverEmail,   
        ActionDateTime,   
        IsSDMValidation,
        DisplayReceiverName,
        ABS(DATEDIFF(SECOND, COALESCE(
            LAG(ActionDateTime) OVER (PARTITION BY SelectionId ORDER BY ActionDateTime), 
            GETDATE()), ActionDateTime)) AS AbsoluteDifferenceInSeconds
    FROM UserEmailNotificationHistorytxn  
) u  
INNER JOIN Selection s ON u.SelectionId = s.SelectionID  
WHERE   
    u.IsSDMValidation = 0  
    AND NOT EXISTS (
        SELECT 1 
        FROM UserEmailNotificationHistorytxn AS inner_u
        WHERE inner_u.SelectionId = u.SelectionId 
          AND inner_u.IsSDMValidation = 1
    )
    AND u.AbsoluteDifferenceInSeconds >= 900;

   --     SELECT  
   --         u.SelectionId,  
   --         s.RequirementID,  
   --         s.CandidateID,  
   --         u.SenderID AS UserID,  
   --         u.ReceiverEmail AS EmailToID ,
			--u.DisplayReceiverName as SDMName
   --     FROM (  
   --         SELECT   
   --             SelectionId,   
   --             SenderID,   
   --             ReceiverEmail,   
   --             ActionDateTime,   
   --             IsSDMValidation,
			--	DisplayReceiverName,
			--	ABS(DATEDIFF(SECOND, COALESCE(
			--   LAG(ActionDateTime) OVER (PARTITION BY SelectionId ORDER BY ActionDateTime), 
			--  GETDATE()), ActionDateTime)) AS AbsoluteDifferenceInSeconds
   --         FROM UserEmailNotificationHistorytxn  
   --     ) u  
   --     INNER JOIN Selection s ON u.SelectionId = s.SelectionID  
   --     WHERE   
   --         u.IsSDMValidation = 0  
   --         AND AbsoluteDifferenceInSeconds >= 900;  
  
        -- Process records row by row  
        DECLARE @RowCounter INT = 1;  
        DECLARE @TotalRows INT; 
		DECLARE @SDMName varchar(200); 
  
        SELECT @TotalRows = COUNT(*) FROM #TempNotificationData;  
  
        WHILE @RowCounter <= @TotalRows  
        BEGIN  
            -- Fetch variables from the temporary table  
            SELECT   
                @SelectionID = SelectionID,  
                @RequirementID = RequirementID,  
                @CandidateID = CandidateID,  
                @UserID = UserID,  
                @EmailToID = EmailToID,
				@SDMName = SDMName
            FROM #TempNotificationData  
            WHERE RowNum = @RowCounter;  
  
            -- Fetch user details for email  
            SELECT   
                @CurrentUserName = UserName,  
                @CurrentUserEmail = Email  
            FROM FromEmailMaster WITH (NOLOCK)  
            WHERE UserId = @UserID AND IsActive = 1 AND ClientAccountTypeID = 1;  
  
            --SELECT @Ext = Extension  
            --FROM UserMaster WITH (NOLOCK)  
            --WHERE UserId = @UserID AND IsActive = 1;  
  
            -- Fetch email template  
            SELECT   
                @EmailBodyCandidate = ViewContent,  
                @EmailSubjects = 'Reminder: Action Required for Candidate Validation'  
            FROM ViewMaster WITH (NOLOCK)  
            WHERE ViewPath = '/Views/MailTemplate/SDMorRecruitmentapprovalReminderMail.cshtml';  
  
            -- Fetch base URL  
            SELECT @RangamCareerSiteUrl = KeyValue  
            FROM AppConfig WITH (NOLOCK)  
            WHERE CompanyID = 1 AND KeyText = 'SiteURL';  
  
            -- Construct the PageLink  
            SET @PageLink = RTRIM(@RangamCareerSiteUrl) + '/Stages/OfferReceived/' +  
                            '?selid=' + CAST(@SelectionID AS VARCHAR) +  
                            '&cid=' + CAST(@CandidateID AS VARCHAR) +  
                            '&rid=' + CAST(@RequirementID AS VARCHAR) +  
                            '&aid=6' +  
                            '&isAMValidation=1';  
  
            -- Replace placeholders in email body  
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#PageLink#', @PageLink);  
    SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#SDMName#', @SDMName);  
            --SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#ExtNo#', 'Ext:' + ISNULL(@Ext, '--'));  
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#UserEmail#', ISNULL(@CurrentUserEmail, '--'));  
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#UserName#', ISNULL(@CurrentUserName, '--'));  
  
   --SELECT   
   --1,  @EmailToID,  @EmailSubjects, @EmailBodyCandidate, 1,   
   --@CandidateID,  @RequirementID, @UserID;  
  
            ---- Send email  
            EXEC [dbo].[Beta_usp_IU_EmailToCandidate]  
                @FromEmailID = 1,  
                @EmailTo = @EmailToID,  
                @EmailSubject = @EmailSubjects,  
                @EmailBody = @EmailBodyCandidate,  
                @EmailSentTypeID = 1,  
                @CandidateID = @CandidateID,  
                @RequirementID = @RequirementID,  
                @UserID = @UserID,  
                @EmailReceiveFromSvcID = NULL,  
                @EmailStatusID = NULL,  
                @IsInstantMail = 0,  
                @CompanyID = @CompanyID;  
  
            SET @RowCounter += 1;  
        END;  
  
        -- Drop temporary table  
        DROP TABLE #TempNotificationData;  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
    END CATCH;  
END;

GO


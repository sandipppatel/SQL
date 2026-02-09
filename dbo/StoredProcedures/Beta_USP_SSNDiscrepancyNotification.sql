CREATE PROCEDURE [dbo].[Beta_USP_SSNDiscrepancyNotification]
/*    
Author  : Brijesh Dixit   
Created On : 26-Feb-2025 
Description : Sending ssn descriency email to am tl and tr           
*/  
    @CandidateID INT = 0,
    @PreviousSSN VARCHAR(250) = '',
    @NewSSN VARCHAR(250) = '',
    @EntryStage VARCHAR(50) = '',
    @CreatedBy INT = 0,
    @SelectionID INT = 0,
    @CompanyID INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY    
        DECLARE @CandidateName NVARCHAR(250);
        DECLARE @EmailBody NVARCHAR(MAX);
        DECLARE @FromEmailID INT, @Ext VARCHAR(5), @CurrentUserEmail VARCHAR(255), @CurrentUserName VARCHAR(50);
        DECLARE @RequirementCode VARCHAR(100), @RequirementJobTitle VARCHAR(150), @url VARCHAR(1000);
        DECLARE @TLAMEmail VARCHAR(2000), @TREmails VARCHAR(2000), @DSDEmails VARCHAR(2000);
        DECLARE @DSDEmailsReplacement VARCHAR(200), @EmailTo VARCHAR(1000), @CC VARCHAR(1000);
        DECLARE @EmailSubject VARCHAR(1000), @EmailText NVARCHAR(MAX), @ID INT, @RequirementID INT;
        
        -- Get Candidate Name
        SELECT @CandidateName = FirstName + ' ' + LastName 
        FROM CandidateMaster WITH(NOLOCK) 
        WHERE CandidateID = @CandidateID;

        -- Get Email Template
        SELECT @EmailBody = ViewContent 
        FROM ViewMaster WITH(NOLOCK) 
        WHERE ViewPath = '/Views/MailTemplate/CandidateNationalIDDiscrepancyNotification.cshtml' 
              AND CompanyID = @CompanyID;
        
        -- Get User Info
        SELECT @Ext = ISNULL(UM.Extension, ''),
               @FromEmailID = FM.FromEmailID,
               @CurrentUserEmail = FM.Email,
               @CurrentUserName = UM.DisplayUserName
        FROM UserMaster UM WITH(NOLOCK)
        INNER JOIN usercompanyTxn ut WITH(NOLOCK) ON ut.userID = UM.userID AND ut.ClientAccountTypeID = 1
        INNER JOIN FromEmailMaster FM WITH(NOLOCK) ON FM.FromEmailID = ut.FromEmailID AND FM.IsActive = 1
        WHERE UM.UserID = 1 AND UM.CompanyID = @CompanyID;
        

        -- Get Requirement Info
        SELECT @RequirementID = RM.RequirementID,
			   @RequirementCode = ISNULL(RM.RequirementCode, '--'),
               @RequirementJobTitle = ISNULL(JTLM.JobTitleText, '--'),
			   @TREmails=(SELECT STUFF(      
        (      
        SELECT ';'+Emails      
        FROM      
        (    
        SELECT um.UserID,      
           um.UserEmail AS Emails,      
           um.RoleID      
        FROM UserMaster UM WITH (NOLOCK)      
         INNER JOIN RequirementAssignTxn assign WITH (NOLOCK) ON UM.UserID = assign.UserID      
         INNER JOIN RequirementUserTxn TLAM WITH (NOLOCK) ON TLAM.RequirementID = assign.RequirementID      
        WHERE um.IsActive = 1      
          AND um.CompanyID = @CompanyID      
          AND assign.RequirementID = s.RequirementID      
          AND assign.IsRequirementAssignedActive = 1      
        ) users      
        FOR XML PATH('')      
        ), 1, 1, '')),
		@TLAMEmail=(SELECT 'staffing@rangam.com;' + STUFF((      
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN RequirementUserTxn TLAM WITH(NOLOCK)      
     ON TLAM.RequirementID=rm.RequirementID      
    LEFT JOIN (      
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK)        
       WHERE um.IsActive=1 AND um.CompanyID=@CompanyID       
      )users ON users.UserID=TLAM.TeamLead or users.UserID=TLAM.AccountManager OR users.UserID = TLAM.SDMID             
    WHERE rm.RequirementID=s.RequirementID       
    FOR XML PATH('')),1,1,'')) , 
	@DSDEmails=(SELECT STUFF((      
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN RequirementUserTxn DSD WITH(NOLOCK)      
     ON DSD.RequirementID=rm.RequirementID      
    LEFT JOIN (      
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK)        
       WHERE um.IsActive=1 AND um.CompanyID=@CompanyID       
      )users ON users.UserID=DSD.DSDID              
    WHERE rm.RequirementID=s.RequirementID       
    FOR XML PATH('')),1,1,'')) 

        FROM SELECTION S 
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
        LEFT JOIN JobTitleMaster JTLM WITH(NOLOCK) ON JTLM.JobTitleID = RM.JobTitleID
        WHERE S.SelectionID = @SelectionID AND RM.CompanyID = @CompanyID;
        
        -- Get Email Recipients
        SELECT @url = KeyValue FROM AppConfig WHERE KeyText = 'SiteURL' AND CompanyID = @CompanyID;
        SELECT @DSDEmailsReplacement = KeyValue FROM AppConfig WHERE KeyText = 'RCI.DSDEmailReplace' AND CompanyID = @CompanyID;

		-- Email settings
        SET @EmailSubject = 'Urgent: National ID Discrepancy Detected for ' + ISNULL(@CandidateName, '-');
        SET @EmailTo = ISNULL(@TLAMEmail, '') + ';' + ISNULL(@TREmails, '') + ';' + ISNULL(@DSDEmails, @DSDEmailsReplacement);
        SET @CC = 'brajeshkumar@rangam.com;vaibhaviraval@rangam.com';

        -- Email content replacement
        IF @EmailBody IS NOT NULL  AND @RequirementCode IS NOT NULL
        BEGIN
            SET @EmailText = @EmailBody;
            SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @url + '/Candidate/Details/' + RTRIM(LTRIM(STR(@CandidateID))));
            SET @EmailText = REPLACE(@EmailText, '#JobURL#', @url + '/Requirement/Details/' + RTRIM(LTRIM(STR(@RequirementID))));
            SET @EmailText = REPLACE(@EmailText, '#CandidateName#', @CandidateName);
            SET @EmailText = REPLACE(@EmailText, '#RequirementCode#', @RequirementCode);
            SET @EmailText = REPLACE(@EmailText, '#RequirementJobTitle#', @RequirementJobTitle);
            SET @EmailText = REPLACE(@EmailText, '#PreviousSSN#', @PreviousSSN);
            SET @EmailText = REPLACE(@EmailText, '#NewSSN#', @NewSSN);
			SET @EmailText = REPLACE(@EmailText, '#CurrentStage#', @EntryStage);
            SET @EmailText = REPLACE(@EmailText, '#UserEmail#', ISNULL(@CurrentUserEmail, '--'));
            SET @EmailText = REPLACE(@EmailText, '#UserName#', ISNULL(@CurrentUserName, '--'));
			SET @EmailText = REPLACE(@EmailText, '#ExtNo#', ISNULL(@Ext, '--'));

            
            -- Send Email Notification
            EXEC Beta_usp_IU_EmailNotificationToUser
                @EmailTo = @EmailTo,    
                @EmailBCC = NULL,    
                @EmailCC = @CC,    
                @EmailSubject =  @EmailSubject,   
                @EmailBody = @EmailText,  
                @FromEmailID = 1, 
                @SenderUserID = 1,
                @CompanyID = @CompanyID,            
                @ID = @ID OUTPUT,
                @RequirementID = @RequirementID,
                @CandidateID = @CandidateID;
        END 
    END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling;    
    END CATCH;    
END;

GO


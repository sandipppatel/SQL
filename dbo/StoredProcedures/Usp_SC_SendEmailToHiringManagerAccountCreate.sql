
CREATE PROCEDURE[Usp_SC_SendEmailToHiringManagerAccountCreate]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 17-03-2022  
-- Replica : Usp_SendEmailToHiringManagerAccountCreate  
-- Description: To send email to support provider hiring manager when account created in SourceAbled  
-- =============================================  
-- Add the parameters for the stored procedure here   
-- Update : Suchit / 22082022 / Template Title Updated  
@UserID  INT = 0,  
@Token Varchar(Max) = NULL  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
         BEGIN TRY  
             --BEGIN TRAN;  
    DECLARE @Email VARCHAR(250) = NULL;      
    DECLARE @EmailSubject VARCHAR(250) = NULL;  
             DECLARE @SiteURL VARCHAR(100)=  
             (  
                 SELECT URLName+'/'  
                 FROM WebsiteURL WITH (NOLOCK)  
                 WHERE URLID = 6  
             ), @ATSSiteURL VARCHAR(100)=  
             (  
                 SELECT URLName  
                 FROM WebsiteURL WITH (NOLOCK)  
                 WHERE URLID = 4  
             ), @TemplateID INT= 99, @EmailBody VARCHAR(MAX)= '', @EmailToCandidateID INT= 0;  
             -- Insert statements for procedure here  
             SELECT @EmailBody = TemplateFile,@EmailSubject = TemplateTitle  
             FROM TemplateMaster WITH (NOLOCK)  
             WHERE TemplateTitle = 'Your hiring manager account has been created';  
      
    SELECT @Email = UserEmail FROM UserMaster UM WITH(NOLOCK) WHERE UserID = @UserID     
                   
             SET @EmailBody = REPLACE(@EmailBody, '#SiteUrl#', @ATSSiteURL);  
             SET @EmailBody = REPLACE(@EmailBody, '#UserName#', ISNULL((SELECT DisplayUserName FROM UserMaster WITH (NOLOCK) WHERE UserEmail = @Email), ''));  
       
             --SET @EmailBody = REPLACE(@EmailBody, '#resetPassword#', ISNULL(@ATSSiteURL+'Account/CreateNewPassword?id='+TalentArbor.dbo.UrlEncode(@Token),''));  
             SET @EmailBody = REPLACE(@EmailBody, '#resetPassword#', ISNULL(@ATSSiteURL+'Account/CreateNewPassword?id='+ @Token ,''));  
             SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@Email, ''));  
               
             INSERT INTO [dbo].[EmailToCandidate]  
             ([FromEmailID],  
              [EmailTo],  
              [EmailSubject],  
              [EmailBody],  
              [EmailSentDate],  
              [EmailSentTypeID],  
              [RequirementID],  
              [UserID],  
              [CompanyID],  
			  [UserTypeID]  
             )  
             VALUES  
             (1,  
              @Email,  
              @EmailSubject,  
              @EmailBody,  
              GETDATE(),  
              1,  
              NULL,  
              @UserID,  
              1,  
              4  
             );  
             SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');  
             EXEC usp_IU_Replica_EmailToCandidate  
                  @EmailToCandidateID;  
             --COMMIT TRAN;  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 BEGIN  
                     EXEC uspErrorHandling;  
                 END;  
             --ROLLBACK TRAN;  
         END CATCH;  
     END;

GO


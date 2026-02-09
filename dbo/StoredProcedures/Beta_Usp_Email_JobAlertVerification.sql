
  
CREATE PROCEDURE [dbo].[Beta_Usp_Email_JobAlertVerification]  
-- =============================================  
-- Author:  Apeksha Patel  
-- Create date: 12-May-2020  
-- Description: Send email to wihtout login/unregisterd candidate for verification of job alert  
---    EXEC [Beta_Usp_Email_JobAlertVerification]  
-- =============================================  
-- Add the parameters for the stored procedure here  
--Update History  
-- =============================================  
--S.NO   Date    Name    Description  
--1    03-Apr-2025   Srishti Gaur  Replace Carrer URL to TA   
-- =============================================  
@JobAlertID                   INT          = 0,  
@Email                        VARCHAR(255) = NULL,  
@CompanyID                    INT          = 0,  
@AutoGenratedSourceProsUserId INT          = 0  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
  
         -- Insert statements for procedure here  
         BEGIN TRY  
             DECLARE @EmailTemplateID INT= 96;  
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '', @RangamCareerSiteUrl VARCHAR(500);  
             SELECT @RangamCareerSiteUrl = KeyValue  
             FROM AppConfig  
             WHERE CompanyID = 1  
                   AND KeyText = 'TalentArbor.SiteUrl';  
             IF(@JobAlertID <> 0  
                AND @JobAlertID IS NOT NULL  
                AND @Email IS NOT NULL  
                AND @Email != '')  
                 BEGIN  
                     BEGIN TRAN;  
                     SELECT @EmailBody = TemplateFile  
                     FROM TemplateMaster WITH (NOLOCK)  
                     WHERE TemplateID = @EmailTemplateID;  
                     SET @EmailBody = REPLACE(@EmailBody, '#JobAlertVerificationURL#', @RangamCareerSiteUrl+'SupportProvider/JobAlert/IUAlert/'+LTRIM(RTRIM(STR(@JobAlertID))));  
                     --SET @EmailBody = REPLACE(@EmailBody, '#CandidateUrl#', @SourceProsUrl+'/Candidate/Details/'+ ltrim(rtrim(str(@candidateID))));  
                     --SET @EmailBody = REPLACE(@EmailBody, '#RequirementCode#', ISNULL(@RequirementCode,''));  
                     --SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName,''));  
  
                     INSERT INTO [dbo].[EmailToCandidate]  
                     ([FromEmailID],  
                      [EmailTo],  
                      [EmailSubject],  
                      [EmailBody],  
                      [EmailSentDate],  
                      [EmailSentTypeID],  
                      [RequirementID],  
                      [UserID],  
                      [CompanyID]  
                     )  
                     VALUES  
                     (1,  
                      @Email,  
                     (  
                         SELECT TemplateTitle  
                         FROM TemplateMaster WITH (NOLOCK)  
                         WHERE TemplateID = @EmailTemplateID  
                     ),  
                      @EmailBody,  
                      GETDATE(),  
                      1,  
                      NULL,  
                      @AutoGenratedSourceProsUserId,  
                      @CompanyID  
                     );  
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');  
                     IF(@EmailToCandidateID > 0)  
                         BEGIN  
                             EXEC Beta_usp_IU_Replica_EmailToCandidate  
                                  @EmailToCandidateID;  
                         END;  
                     COMMIT TRAN;  
                     SELECT @JobAlertID --AS '@JobAlertID';  
                 END;  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRAN;  
             EXEC uspErrorHandling;  
             SELECT 0 AS 'Result';  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO


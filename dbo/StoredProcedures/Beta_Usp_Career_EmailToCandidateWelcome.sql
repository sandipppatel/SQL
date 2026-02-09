
    
CREATE PROCEDURE [dbo].[Beta_Usp_Career_EmailToCandidateWelcome]    
-- =============================================    
-- Author:  Apeksha Patel    
-- Create date: 26-March-2019    
-- Description: Send email on Candidate On Registration / On first step of reg.    
--EXEC [dbo].[Beta_Usp_Career_EmailToCandidateWelcome]    
-- =============================================    
-- Add the parameters for the stored procedure here    
/*    
 Change History    
 Sr,No       Name     Date    Changes     
 1)   Shailesh Desai       13 SEPT 2023       Sent Password set link in Email     
 2)   Srishti Gaur   03-Apr-2025  Change carrer url to ta    
 =============================================    
*/    
    
    
@EmailTo                     VARCHAR(255) = NULL,    
@Password       VARCHAR(max) = NULL,    
@CompanyID                    INT           = 0,    
@AutoGenratedSourceProsUserId INT           = 0    
AS    
     BEGIN    
         SET NOCOUNT ON;    
         BEGIN TRY    
             DECLARE @EmailTemplateID INT= 84;        
               
         
    
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '',@CandidateID INT= 0,@FirstName VARCHAR(100)= '', @WebUrl VARCHAR(250)= NULL;    
             SELECT @WebUrl = URLName    
             FROM WebsiteURL WITH (NOLOCK)    
             WHERE URLID = 13;    
    
    SELECT TOP 1 @WebUrl = KeyValue    
    FROM AppConfig  WITH (NOLOCK)    
    WHERE CompanyID = 1    
      AND KeyText = 'TalentArbor.JobSeeker.SiteURL';    
    
             IF( @EmailTo  IS NOT NULL    
                AND @EmailTo  != ''    
                AND @Password  IS NOT NULL    
                AND @Password  != '')    
     IF EXISTS    
             (    
                 SELECT 1    
                 FROM CandidateMaster WITH (NOLOCK)    
                 WHERE Email = @EmailTo    
             )    
                 BEGIN    
      SELECT TOP 1 @CandidateID = CandidateID    
      ,@FirstName = FirstName    
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] WITH (NOLOCK)    
                     WHERE Email = @EmailTo;    
                     BEGIN TRAN;    
                     SELECT @EmailBody = TemplateFile    
                     FROM TemplateMaster WITH (NOLOCK)    
                     WHERE TemplateID = @EmailTemplateID;    
            
         SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', ISNULL(@FirstName,''));    
                        SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@EmailTo,''));    
         SET @EmailBody = REPLACE(@EmailBody, '#Password#', '<a href=''' + CONCAT(@WebUrl,@Password) + '''>click here to reset your password.</a>');    
         SET @EmailBody = REPLACE(@EmailBody, '#CurrentOpenings#', ISNULL(@WebUrl,''));    
    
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
                      @EmailTo,     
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
                     IF(@EmailToCandidateID > 0    
                        AND @CandidateID != 0)    
                         BEGIN    
          INSERT INTO [dbo].[EmailToCandidateTxn]    
                             (EmailToCandidateID,    
                              CandidateID    
                             )    
                 VALUES    
                             (@EmailToCandidateID,    
                              @CandidateID    
                             );    
    
                             EXEC Beta_usp_IU_Replica_EmailToCandidate    
                                  @EmailToCandidateID;    
                         END;    
                     COMMIT TRAN;    
                     SELECT 1 AS 'Result';    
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


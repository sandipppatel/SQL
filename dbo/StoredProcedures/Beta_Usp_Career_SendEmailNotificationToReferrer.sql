  
  
  
CREATE PROCEDURE [dbo].[Beta_Usp_Career_SendEmailNotificationToReferrer]  
   
/*====================================================================================================  
Author  : Ravisha Joshi  
Created On : 06-Mar-2024  
Description : [Beta_Usp_Career_IU_CandidateRefferal]  
Parameters : EXEC  [dbo].[Beta_Usp_Career_SendEmailNotificationToReferrer]  
====================================================================================================  
*/  
@CandidateID     INT           = 0,  
@CompanyID      INT           = 0  
  
AS  
 BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   DECLARE @ViewPath VARCHAR(50)= '/Views/MailTemplate/GratitudeforReferral.cshtml';  
             
   DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '',  
   @JobTitle VARCHAR(500)= NULL,  
   @SourceProsUrl varchar(500),  
   @CandidateName varchar(500),  
   @ReferrerID INT = 0,  
   @ReferrerName varchar(500),  
   @ReferrerEmail varchar(500),  
   @AutoGenratedSourceProsUserId INT = 55;  
  
   select @SourceProsUrl=KeyValue from AppConfig where CompanyID=1 and KeyText='TalentArbor.SiteURL'   
  
   IF( @CandidateID  IS NOT NULL  
                AND @CandidateID  <> 0)  
                 BEGIN  
                       
                     SELECT @CandidateName = FirstName + ' ' + ISNULL(MiddleName + ' ', '') + LastName   
      FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID  
        
      SELECT @ReferrerName = ReferredName ,   
       @ReferrerEmail = ReferredEmail  
      FROM CandidateReferral WITH(NOLOCK) WHERE CandidateID = @CandidateID  
  
      IF EXISTS( SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email = @ReferrerEmail)  
      BEGIN  
       SET @ReferrerID = ( SELECT TOP 1 CandidateID  
       FROM CandidateMaster WITH(NOLOCK) WHERE Email = @ReferrerEmail)  
      END       
  
      SELECT @EmailBody = ViewContent  
                     FROM ViewMaster WITH (NOLOCK)  
                     WHERE ViewPath = @ViewPath;        
                         
      SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName,''));  
      SET @EmailBody = REPLACE(@EmailBody, '#ReferrerName#', ISNULL(@ReferrerName,''));  
  
      IF (@EmailBody IS NOT NULL  
      AND @CandidateName IS NOT NULL AND @CandidateName <> ''  
      AND @ReferrerEmail IS NOT NULL AND @ReferrerEmail <> '')  
      BEGIN  
      BEGIN TRAN;  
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
       @ReferrerEmail,  
       (  
       SELECT ViewName  
       FROM ViewMaster WITH (NOLOCK)  
       WHERE ViewPath = @viewPath  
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
      AND @ReferrerID <> 0)  
      BEGIN  
       INSERT INTO [dbo].[EmailToCandidateTxn]  
        (  
        EmailToCandidateID,  
        CandidateID  
        )  
       VALUES  
        (  
        @EmailToCandidateID,  
        @ReferrerID  
        );      
         
       EXEC Beta_usp_IU_Replica_EmailToCandidate  
        @EmailToCandidateID;  
          
      END;  
      COMMIT TRAN;   
      END  
                       
                      
                     SELECT 1 AS 'Result';  
                 END;  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
  SELECT 0  
 END CATCH;  
 END;

GO


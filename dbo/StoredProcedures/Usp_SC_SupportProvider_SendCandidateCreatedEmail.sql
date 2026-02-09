CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_SendCandidateCreatedEmail]  
-- =============================================    
 -- Author  : Shilpa Kulkarni    
 -- Create date :   19 Dec 2024  
 -- Description :  Send email to candidate  After uploads from support provider    
 -- Parameters :     
 -- =============================================    
    
@UserID INT = 0,    
@CompanyID INT = 0,    
@CandidateID INT = 0    
  --select @SiteUrl =   -- Change to Staging url on release    
           
AS    
       BEGIN    
     BEGIN TRY     
            DECLARE @Email VARCHAR(250) = NULL;    
            DECLARE @ProviderName VARCHAR(250) = NULL;    
         DECLARE @FirstName VARCHAR(250) = NULL;    
         DECLARE @EmailToCandidateID INT= 0;    
         DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL    
         DECLARE @EmailBody VARCHAR(MAX)=NULL    
         --DECLARE @TableHTML VARCHAR(MAX)='';    
          DECLARE @SiteUrl VARCHAR(200) = null;    
        SELECT TOP 1 @SiteUrl = KeyValue FROM appConfig WHERE KeyText = 'SiteUrl'  
         -- Change to Staging on release    
                     SELECT @EmailBody = Body from [TenantTemplateTxn] where Title='CandidateAddedByProvider'      
         SELECT TOP 1 @ProviderName = SupportProviderName from SupportProviderMAster spm inner join SupportProviderCandidateConnection spcc  
        on spm.SupportProviderId = spcc.SupportProviderId where spcc.CandidateID = @CandidateID    
         SELECT @FirstName =  FirstName  from CandidateMaster cm where CandidateID = @CandidateID    
         SELECT @Email =  Email  from CandidateMaster cm where CandidateID = @CandidateID    
    
         SET @EmailBodyReplace =@EmailBody    
            
                 
    
               
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#link-set-password#',ISNULL(@SiteUrl+'/forgot-password?loginType=2',''));    
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ProviderName#', ISNULL(@ProviderName,''));    
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#FirstName#',ISNULL(@FirstName,''));    
           
                                  
       INSERT INTO dbo.EmailToCandidate    
          (FromEmailID,    
          EmailTo,    
          EmailSubject,    
          EmailBody,    
          EmailSentDate,    
          EmailSentTypeID,    
          UserTypeID,    
          CompanyID,    
          UserID)    
        VALUES    
          (1,     
           @Email,    
           @ProviderName + ' has added you to TalentArbor!',    
           @EmailBodyReplace,    
           GETDATE(),    
           1,     
           1,      
           @CompanyID,             
           @UserID);    
             
       END TRY    
       BEGIN CATCH    
        EXEC uspErrorHandling;    
       END CATCH;    
       END

GO


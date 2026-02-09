    
CREATE PROCEDURE [Beta_usp_IU_WelcomeUserEmailSend]      
-- =============================================      
-- Author      : Srishti Gaur      
-- Create date : 30/Nov/2023      
-- Description : Beta_usp_IU_WelcomeUserEmailSend      
/*       
Changed History      
SrNo Updated Date  Updated By   DESC      
1  04-March-2024  Srishti Gaur  Added code to updatae SourcePros Logo in email template, and updated Email CC, BCC to get email notifications for tech team      
2  22-Aug-2025   Ravisha    Changed the email as per TA template    
*/      
-- =============================================      
    @EmailTo VARCHAR(250) = NULL,      
    @EmailCc VARCHAR(250) = NULL,      
    @EmailBcc VARCHAR(250) = NULL,      
    @EmailSubject NVARCHAR(1000)      
      
AS      
BEGIN      
    BEGIN TRY      
        SET NOCOUNT ON;      
      
  DECLARE @EmailBody NVARCHAR(MAX)      
        DECLARE @FullName NVARCHAR(100);      
        DECLARE @LoginLink NVARCHAR(1000);      
  DECLARE @EmailReportTo VARCHAR(1000) = '';      
  DECLARE @SourceProsLogoURL varchar(1000)='';      
  DECLARE @SourceProsURL varchar(1000)='', @TAUrl varchar(500) = '';      
      
  select @EmailReportTo = UserEmail from UserMaster WITH (NOLOCK) where UserID = @EmailCc and CompanyID = 1;      
      
        SELECT @EmailBody = ViewContent FROM ViewMaster WITH (NOLOCK) WHERE ViewPath = '/Views/MailTemplate/WelcomeUser.cshtml' AND CompanyID = 1;      
  SELECT @FullName = DisplayUserName FROM UserMaster WITH (NOLOCK) where UserEmail = @EmailTo;      
  SELECT @SourceProsURL = KeyValue from AppConfig WITH (NOLOCK) where KeyText = 'SiteURL.CRA' and CompanyID = 1;       
        
  SET @SourceProsLogoURL = @SourceProsURL + 'Content/MailtemplateImages/logo.png';      
  SET @TAUrl = (SELECT keyvalue from AppConfig with(nolock) where keytext = 'TalentArbor.SiteUrl' and CompanyID = 1)      
  SET @LoginLink = @TAUrl + 'login';     

  IF(@EmailBody IS NOT NULL)      
   BEGIN          
          
    SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@EmailTo,''))       
    SET @EmailBody=REPLACE(@EmailBody,'#FullName#',ISNULL(@FullName,''))       
    SET @EmailBody=REPLACE(@EmailBody,'#LoginLink#',ISNULL(@LoginLink,''))       
      
    SET @EmailBody=REPLACE(@EmailBody,'#SourceProslogo#',ISNULL(@SourceProsLogoURL,''))       
    SET @EmailBody=REPLACE(@EmailBody,'#sourceproslogo#',ISNULL(@SourceProsLogoURL,''))       
    SET @EmailBody=REPLACE(@EmailBody,'#SiteUrl#',ISNULL(@TAUrl,''))       
    
             
          
    DECLARE @EID INT=0,@CompanyID INT=1,@FromEmailID INT=null,@UserID INT=null;      
    EXEC Beta_usp_IU_EmailNotificationToUser        
     @EmailTo,      
     @EmailBcc,      
     @EmailReportTo,      
     @EmailSubject,      
     @EmailBody,      
     @FromEmailID,      
     @UserID,      
     @CompanyID,      
     @EID OUTPUT      
   END      
    END TRY      
      
    BEGIN CATCH      
        EXEC dbo.Usperrorhandling;      
    END CATCH;      
END

GO


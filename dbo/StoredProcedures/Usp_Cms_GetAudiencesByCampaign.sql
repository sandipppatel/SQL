  
  
    
CREATE PROCEDURE [dbo].[Usp_Cms_GetAudiencesByCampaign]          
--==============================================================          
--Author  : Nehal T          
--Created Date : 05-16-2025          
--Description : Get Audience Ids          
--Parameters : Exec [Usp_Cms_GetAudiencesByCampaign] 13          
--     @campaignId = 8          
-- This will entertain Audiences for the current day. - Make sure before campaign run.          
--==============================================================           
      @campaignId INT = 0          
AS          
BEGIN          
 BEGIN TRY ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED          
  SET NOCOUNT ON          
  IF @campaignId <> 0          
  BEGIN           
 select C.CampaignId        
 ,c.CampaignName        
 ,c.CampaignType        
 ,c.ScheduledAt        
 ,c.SendMethod        
 ,c.CampaignType        
 ,CET.Body as EmailTemplateBody        
 ,CET.Subject   as EmailTemplateSubject 
 ,CET.TemplateName          
 ,CSMS.Message as SmsBody        
 from Cms_Campaigns C WITH(NOLOCK)        
 LEFT JOIN Cms_Campaign_Templates_Map cm with(NOLOCK)         
  ON C.CampaignId=cm.CampaignId        
 LEFT JOIN Cms_CampaignEmailTemplates CET WITH(NOLOCK)        
  ON CET.TemplateId=CM.EmailTemplateId        
 LEFT JOIN Cms_CampaignsmsTemplates CSMS WITH(NOLOCK)        
  ON CSMS.TemplateId=cm.SMSTemplateId    
 where cm.CampaignId=@campaignId        
          
       DECLARE @Type VARCHAR(90)  
  
    select @Type=CampaignType FROM Cms_Campaigns C WITH(NOLOCK) WHERE C.CampaignId=@campaignId        
      IF(@Type='Email')  
  BEGIN  
    SELECT A.AudienceId,           
     B.FirstName + ' ' + B.LastName As [Name],           
     B.Email,           
     B.Phone        
    FROM [dbo].[Cms_Campaign_Audience_Map] A           
    INNER JOIN [dbo].[Cms_CampaignAudience] B ON A.AudienceId = B.AudienceId          
     WHERE A.CampaignId = @campaignId-- AND CAST(B.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)   
     AND B.Email NOT IN (select Email from [Cms_CampaignAudience] WITH(NOLOCK)  
   WHERE IsSubscribedEmail=0)  
  END  
  ELSE IF(@Type='SMS')  
  BEGIN  
   SELECT A.AudienceId,           
     B.FirstName + ' ' + B.LastName As [Name],           
     B.Email,           
     B.Phone        
    FROM [dbo].[Cms_Campaign_Audience_Map] A           
    INNER JOIN [dbo].[Cms_CampaignAudience] B ON A.AudienceId = B.AudienceId          
     WHERE A.CampaignId = @campaignId-- AND CAST(B.CreatedAt AS DATE) = CAST(GETDATE() AS DATE)   
     AND B.Phone NOT IN (select phone from [Cms_CampaignAudience] WITH(NOLOCK)  
   WHERE IsSubscribedSMS=0)  
  END  
  END           
        SET NOCOUNT OFF          
 END TRY          
 BEGIN CATCH          
  EXEC uspErrorHandling            
 END CATCH;          
END

GO




  
CREATE PROCEDURE [dbo].[Usp_Cms_GetEmailSmsCampaignTrackReport] 
--Author  : Nehal T   
--Created On : 06/02/2025  
--Description : Get Email and Sms Campaign Track Report
--EXEC [dbo].[Usp_Cms_GetEmailSmsCampaignTrackReport] 
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON 
  
  SELECT  
      A.[CampaignId] As EmailCampaignId, 
	  CampaignName As EmailCampaignName,
	  EventType As EmailCampaignEventType,
	  count(EventType) as EmailEventTypeCount
  FROM [TalentArbor].[dbo].[Cms_CampaignEmailTracking] A
	INNER JOIN Cms_Campaigns B ON A.CampaignId = B.CampaignId 
  GROUP BY 
      A.[CampaignId],CampaignName, [EventType]  

  SELECT  
      A.[CampaignId] As SmsCampaignId,
	  CampaignName As SmsCampaignName,
	  EventType As SmsCampaignEventType,
	  count(EventType) as SmsEventTypeCount
  FROM [TalentArbor].[dbo].[Cms_CampaignSMSTracking] A
	INNER JOIN Cms_Campaigns B ON A.CampaignId = B.CampaignId 
  GROUP BY 
      A.[CampaignId], CampaignName, [EventType]
     
	 
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


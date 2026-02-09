

  
CREATE PROCEDURE [dbo].[Usp_Cms_GetCampaignApprovalByLatestDate] 
--Author  : Nehal T   
--Created On : 05/29/2025  
--Description : Get Campaigns Approval By Latest date-update by haresh
--EXEC [dbo].[Usp_Cms_GetCampaignApprovalByLatestDate] 
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON 

  SELECT distinct top 1
	ApprovalId, 
	Aprl.CampaignId, 
	ApprovedBy, 
	ApprovalDate, 
	CASE WHEN ApprovalStatus = '0' THEN 0 ELSE 1 END as ApprovalStatus, 
	ApprovedDate,
	STRING_AGG(ccam.AudienceId, ',') WITHIN GROUP (ORDER BY ccam.AudienceId) AS Audiences
  FROM Cms_CampaignApproval Aprl 
	INNER JOIN Cms_Campaign_Audience_Map ccam ON Aprl.CampaignId = ccam.CampaignId
  WHERE ApprovalStatus = 1
  GROUP BY ApprovalId, Aprl.CampaignId, ApprovedBy, ApprovalDate, ApprovalStatus, ApprovedDate
  ORDER BY ApprovalDate DESC
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


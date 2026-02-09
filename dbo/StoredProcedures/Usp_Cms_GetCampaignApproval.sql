

  
CREATE PROCEDURE [dbo].[Usp_Cms_GetCampaignApproval] 
--Author  : Nehal T   
--Created On : 05/29/2025  
--Description : Get Campaigns Approval By ApprovalId
--EXEC [dbo].[Usp_Cms_GetCampaignApproval] 1
@ApprovalId INT = 0 
AS  
BEGIN  
 BEGIN TRY  
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON 

  SELECT ApprovalId, 
	Aprl.CampaignId, 
	ApprovedBy, 
	ApprovalDate, 
	CASE WHEN ApprovalStatus = '0' THEN 0 ELSE 1 END as ApprovalStatus, 
	ApprovedDate
  FROM Cms_CampaignApproval Aprl 
  WHERE ApprovalId = @ApprovalId
  
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


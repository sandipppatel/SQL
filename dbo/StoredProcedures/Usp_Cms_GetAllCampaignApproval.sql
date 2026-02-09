
  
    
CREATE PROCEDURE [dbo].[Usp_Cms_GetAllCampaignApproval]   
--Author  : Nehal T     
--Created On : 05/28/2025    
--Description : Get all Campaigns for Approval  
--EXEC [dbo].[Usp_Cms_GetAllCampaignApproval] 1, 20  
@PageNo INT = 1    
,@PageSize INT = 20    
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON   
   DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize   
  
  SELECT ApprovalId,   
 Aprl.CampaignId,   
 SS.CampaignName,  
 SS.CampaignType as CampaignType,  
 CreatedAt,  
 SS.ScheduledAt,  
 CASE WHEN SS.SendMethod = 1 THEN 'Instant' ELSE 'Scheduled Later' END as SendMethod,  
 ApprovedBy=um.DisplayUserName,   
 ApprovalDate,   
 ApprovalStatus=cast(ApprovalStatus as int),   
 ApprovedDate,
 COUNT(0) OVER () AS TotalCount
  FROM Cms_CampaignApproval Aprl WITH (NOLOCK)   
 INNER JOIN Cms_Campaigns SS WITH (NOLOCK) ON Aprl.CampaignId = SS.CampaignId  
  LEFT join UserMaster um with(nolock) on um.UserID=Aprl.ApprovedBy
  ORDER BY ApprovalDate DESC Offset @firstRecord ROWS    
    
  FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO



  
    
CREATE  PROCEDURE [dbo].[Usp_Cms_GetAllCampaignEmailTemplates]   
--Author  : Haresh Kyada     
--Created On : 7/10/2025    
--Description : Get all Campaigns for Approval  
--EXEC [dbo].[Usp_Cms_GetAllCampaignEmailTemplates] 1, 20  
@PageNo INT = 1    
,@PageSize INT = 20    
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON   
   DECLARE @firstRecord INT    
    
  SET @firstRecord = (@pageNo - 1) * @pageSize   
  
  SELECT 
			sm.TemplateId
			,sm.StateTemplateId
			,sm.TemplateName
			,sm.Subject
			,sm.Body
			,sm.CreatedBy
			,sm.CreatedAt
			,um.DisplayUserName
			,states.StateName
			,COUNT(0) OVER () AS TotalCount
      FROM [dbo].[Cms_CampaignEmailTemplates] sm with(nolock) 
		inner join UserMaster um with(nolock) 
			on sm.createdby=um.userid
		inner join [Cms_CampaignStateTemplates] states with(nolock)
			on states.StateTemplateId=sm.StateTemplateId
 
		ORDER BY TemplateId DESC Offset @firstRecord ROWS
		FETCH NEXT @pageSize rows ONLY;    
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


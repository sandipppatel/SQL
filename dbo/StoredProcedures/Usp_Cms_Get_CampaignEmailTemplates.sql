
  
    
CREATE  PROCEDURE [dbo].[Usp_Cms_Get_CampaignEmailTemplates]   
--Author  : Haresh Kyada     
--Created On : 7/10/2025    
--Description : Get all Campaigns for Approval  
--EXEC [dbo].[Usp_Cms_Get_CampaignEmailTemplates] 1, 20  
@TemplateId INT = 0   
AS    
BEGIN    
 BEGIN TRY    
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET NOCOUNT ON        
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
      FROM [dbo].[Cms_CampaignEmailTemplates] sm with(nolock) 
		inner join UserMaster um with(nolock) 
			on sm.createdby=um.userid
		inner join [Cms_CampaignStateTemplates] states with(nolock)
			on states.StateTemplateId=sm.StateTemplateId
 
		WHERE TemplateId =@TemplateId
    
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


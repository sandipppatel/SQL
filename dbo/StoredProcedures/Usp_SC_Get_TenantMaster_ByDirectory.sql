     
    
CREATE PROCEDURE [dbo].[Usp_SC_Get_TenantMaster_ByDirectory]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 03-09-2023    
-- EXEC Usp_SC_Get_TenantMaster_ByDirectory 'oh'    

/*
Suchit		24.11.2025		State Join Added
*/
-- =============================================    
@DomainDirectory AS NVARCHAR(500)    
AS    
BEGIN    
 SET NOCOUNT ON;    
 BEGIN TRY    
  SELECT    
   TM.TenantMasterId        
     ,TM.SiteName        
     ,TM.FolderName        
     ,TM.Host        
     ,TM.Description        
     ,TM.CompanyId        
     ,TM.ClientId        
     ,TM.CountryId        
     ,TM.PrimaryColor        
     ,TM.SecondaryColor        
     ,TM.IsActive        
     ,TM.CommunityClientId        
     ,TM.DomainDirectory  
	 
	 ,SM.StateName
	 ,SM.StateShortName
  ,TM.CaseManagementClientId   
  FROM [dbo].[TenantMaster] TM WITH (NOLOCK)   
  LEFT JOIN StateMaster SM WITH (NOLOCK) 
	ON TM.StateId = SM.StateID
  WHERE TM.DomainDirectory = @DomainDirectory    
 END TRY    
 BEGIN CATCH     
  EXEC uspErrorHandling;    
 END CATCH;    
 SET NOCOUNT OFF;    
END

GO


  
CREATE PROCEDURE [Usp_SC_GetAll_TenantMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 08-07-2021  
-- Description: Get all tenant master list  
-- EXEC Usp_SC_GetAll_TenantMaster 1  
-- =============================================  
@IsAllRoleAccess AS BIT = NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
   SELECT TM.TenantMasterId
   ,TM.SiteName  
   ,TM.FolderName
   ,TM.Host
   ,TM.Description
   ,TM.CompanyId  
   ,TM.ClientId 
   ,TM.CountryId  
   ,TM.PrimaryColor 
   ,TM.SecondaryColor
   ,TM.CommunityClientId 
   ,TM.DomainDirectory 
   ,TM.ParentTenantMasterId
   ,TM.StateId
   ,TM.CaseManagementClientId
   ,PTM.SiteName AS ParentSiteName  
  FROM [dbo].[TenantMaster] TM WITH(NOLOCK) 
  LEFT JOIN TenantMaster PTM WITH(NOLOCK) 
  ON TM.ParentTenantMasterId = PTM.TenantMasterId
  WHERE TM.IsActive = 1   
 AND (TM.IsAllRoleAccess = @IsAllRoleAccess OR (@IsAllRoleAccess = 0 AND (1 = 1)))  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO


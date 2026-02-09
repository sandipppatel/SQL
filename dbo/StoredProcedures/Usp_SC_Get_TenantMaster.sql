  
CREATE PROCEDURE [Usp_SC_Get_TenantMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 13-07-2021  
-- EXEC Usp_SC_Get_TenantMaster 1  
-- =============================================  
@TenantMasterId AS INT = 0  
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
	 ,TM.CaseManagementClientId
  FROM [dbo].[TenantMaster] TM WITH (NOLOCK)  
  WHERE TM.TenantMasterId = @TenantMasterId  
 END TRY  
 BEGIN CATCH   
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO


  
CREATE PROCEDURE [Usp_SC_Delete_TenantDynamicContent]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 31-28-2024   
-- =============================================  
@TenantDynamicContentId AS INT = 0  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
   DELETE FROM [dbo].[TenantDynamicContent] WHERE TenantDynamicContentId = @TenantDynamicContentId;  
 END TRY  
 BEGIN CATCH  
     IF @@TRANCOUNT > 0  
         ROLLBACK TRANSACTION;  
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO


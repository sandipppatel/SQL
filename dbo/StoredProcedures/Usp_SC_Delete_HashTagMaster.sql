

 
     
CREATE PROCEDURE [Usp_SC_Delete_HashTagMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 25-06-2024   
-- =============================================  
@HashTagMasterId AS INT = 0  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
   DELETE FROM [dbo].[HashTagMaster] WHERE HashTagMasterId = @HashTagMasterId;  
 END TRY  
 BEGIN CATCH  
     IF @@TRANCOUNT > 0  
         ROLLBACK TRANSACTION;  
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO


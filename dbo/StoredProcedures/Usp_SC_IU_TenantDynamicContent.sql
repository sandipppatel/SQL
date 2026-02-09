  
CREATE PROCEDURE [Usp_SC_IU_TenantDynamicContent]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 31-08-2024   
-- =============================================  
@DynamicContent AS NVARCHAR(MAX),  
@TenantDynamicContentId AS INT = 0,  
@TenantDynamicContentType AS INT,  
@UserId AS INT = 0,  
@TenantMasterId AS INT = 0     
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
  IF NOT EXISTS (SELECT TOP 1 * FROM TenantDynamicContent WITH(NOLOCK) WHERE TenantDynamicContentId = @TenantDynamicContentId)  
  BEGIN  
   BEGIN TRANSACTION;  
    INSERT INTO [dbo].[TenantDynamicContent]  
     (TenantMasterId
     ,TenantDynamicContentType
     ,DynamicContent  
     ,[CreatedBy]  
     ,[CreatedDate] )  
    VALUES  
     (@TenantMasterId  
     ,@TenantDynamicContentType  
     ,@DynamicContent   
     ,@UserId  
     ,GETDATE())  
   COMMIT TRANSACTION;  
   SET @TenantDynamicContentId = IDENT_CURRENT('TenantDynamicContent');  
  END;  
  ELSE  
  BEGIN  
   BEGIN TRANSACTION;  
    UPDATE [dbo].[TenantDynamicContent]  
      SET TenantMasterId = @TenantMasterId  
         ,TenantDynamicContentType = @TenantDynamicContentType  
         ,DynamicContent = @DynamicContent   
         ,[UpdatedBy] = @UserId  
         ,[UpdatedDate] = GETDATE()  
    WHERE TenantDynamicContentId = @TenantDynamicContentId;  
   COMMIT TRANSACTION;    
  END;  
  
  SELECT @TenantDynamicContentId;  
 END TRY  
 BEGIN CATCH  
     IF @@TRANCOUNT > 0  
         ROLLBACK TRANSACTION;  
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO


  CREATE PROCEDURE [Usp_SC_IU_TenantTemplateTxn]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 23-07-2021        
-- Description: IU Tenant Template Txn        
-- History-------------------------------------        
/*        
 Name  Date  Description        
 Suchit  03-09-22 Tenant Layout Added    +    
 Suchit 10-07-24 [TenantTemplateCategoryMasterId] added    
Suchit 20-08-24 @ForInternalUser added  
*/        
-- =============================================        
@TenantTemplateTxnId AS INT = 0,        
@TenantTemplateTypeId AS INT = 0,        
@TenantMasterId AS INT = 0,        
@Title AS NVARCHAR(512) = '',        
@Subject AS NVARCHAR(512) = '',        
@Body AS NVARCHAR(MAX) = '',             
@TenantTemplateLayoutTxnId AS INT = NULL,        
@UserId AS INT = NULL,      
@TenantTemplateCategoryMasterId AS INT = NULL,  
@ForInternalUser AS BIT = 0  
  
AS        
BEGIN        
 SET NOCOUNT ON;        
 BEGIN TRY        
  IF NOT EXISTS (SELECT TOP 1        
     *        
    FROM TenantTemplateTxn TTT WITH (NOLOCK)        
    WHERE TTT.TenantTemplateTxnId = @TenantTemplateTxnId)        
  BEGIN        
   BEGIN TRANSACTION;        
   INSERT INTO [dbo].[TenantTemplateTxn] ([TenantTemplateTypeId]        
   , [TenantMasterId]        
   , [Title]        
   , [Subject]        
   , [Body]            
   , [IsActive]        
   , [TenantTemplateLayoutTxnId]        
   , [CreatedBy]        
   , [CreatedDate]      
   ,[TenantTemplateCategoryMasterId]  
   ,[ForInternalUser])        
    VALUES (@TenantTemplateTypeId, @TenantMasterId, @Title, @Subject, @Body,  1, @TenantTemplateLayoutTxnId, @UserId, GETDATE(), @TenantTemplateCategoryMasterId,@ForInternalUser)        
   COMMIT TRANSACTION;        
   SET @TenantTemplateTxnId = IDENT_CURRENT('TenantTemplateTxn');        
        
   INSERT INTO [dbo].[TenantTemplateHistoryTxn] ([TenantTemplateTxnId]        
   , [TenantTemplateTypeId]        
   , [TenantMasterId]        
   , [Title]        
   , [Subject]        
   , [Body]            
   , [IsActive]        
   , [TenantTemplateLayoutTxnId]        
   , [CreatedBy]        
   , [CreatedDate]   )        
        
    SELECT        
     [TenantTemplateTxnId]        
       ,[TenantTemplateTypeId]        
       ,[TenantMasterId]        
       ,[Title]        
       ,[Subject]        
       ,[Body]             
       ,[IsActive]        
       ,[TenantTemplateLayoutTxnId]        
       ,@UserId        
       ,GETDATE()        
    FROM TenantTemplateTxn WITH (NOLOCK)        
    WHERE TenantTemplateTxnId = @TenantTemplateTxnId;        
        
  END;        
  ELSE        
  BEGIN        
        
   INSERT INTO [dbo].[TenantTemplateHistoryTxn] ([TenantTemplateTxnId]        
   , [TenantTemplateTypeId]        
   , [TenantMasterId]        
   , [Title]        
   , [Subject]        
   , [Body]            
   , [IsActive]        
   , [TenantTemplateLayoutTxnId]        
   , [CreatedBy]        
   , [CreatedDate])        
        
    SELECT        
     [TenantTemplateTxnId]        
       ,[TenantTemplateTypeId]        
       ,[TenantMasterId]        
       ,[Title]        
       ,[Subject]        
       ,[Body]            
       ,[IsActive]        
       ,[TenantTemplateLayoutTxnId]        
       ,@UserId        
       ,GETDATE()        
    FROM TenantTemplateTxn WITH (NOLOCK)        
    WHERE TenantTemplateTxnId = @TenantTemplateTxnId;        
        
   UPDATE [dbo].[TenantTemplateTxn]        
   SET [TenantTemplateTypeId] = @TenantTemplateTypeId        
      ,[TenantMasterId] = @TenantMasterId        
      ,[Title] = @Title        
      ,[Subject] = @Subject        
      ,[Body] = @Body              
      ,[TenantTemplateLayoutTxnId] = @TenantTemplateLayoutTxnId        
      ,[UpdatedBy] = @UserId        
      ,[UpdatedDate] = GETDATE()      
   ,[ForInternalUser] = @ForInternalUser  
   ,[TenantTemplateCategoryMasterId] = @TenantTemplateCategoryMasterId      
   WHERE TenantTemplateTxnId = @TenantTemplateTxnId        
  END;        
  SELECT        
   @TenantTemplateTxnId;        
 END TRY        
 BEGIN CATCH        
  IF @@TRANCOUNT > 0        
   ROLLBACK TRANSACTION;        
  EXEC uspErrorHandling;        
 END CATCH;        
 SET NOCOUNT OFF;        
END

GO


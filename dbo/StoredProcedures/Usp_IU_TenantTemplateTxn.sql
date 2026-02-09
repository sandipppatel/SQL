
CREATE PROCEDURE [Usp_IU_TenantTemplateTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-07-2021
-- Description:	IU Tenant Template Txn
-- =============================================
@TenantTemplateTxnId AS INT = 0,
@TenantTemplateTypeId AS INT = 0,
@TenantMasterId AS INT = 0,
@Title AS nvarchar(512) = '',
@Subject AS nvarchar(512) = '',
@Body AS nvarchar(max) = '',
@HashTags AS nvarchar(max) = '' 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1 * FROM TenantTemplateTxn TTT WITH(NOLOCK) WHERE TTT.TenantTemplateTxnId = @TenantTemplateTxnId)
			BEGIN
			BEGIN TRANSACTION;
				INSERT INTO [dbo].[TenantTemplateTxn]
				   ([TenantTemplateTypeId]
				   ,[TenantMasterId]
				   ,[Title]
				   ,[Subject]
				   ,[Body]
				   ,[HashTags]
				   ,[IsActive])
					VALUES
				   (@TenantTemplateTypeId
				   ,@TenantMasterId
				   ,@Title
				   ,@Subject
				   ,@Body
				   ,@HashTags
				   ,1)
			 COMMIT TRANSACTION;
		SET @TenantTemplateTxnId = IDENT_CURRENT('TenantTemplateTxn');
		END;
		ELSE
			BEGIN
			UPDATE [dbo].[TenantTemplateTxn]
			 SET [TenantTemplateTypeId] = @TenantTemplateTypeId 
			    ,[TenantMasterId] = @TenantMasterId 
			    ,[Title] = @Title
				,[Subject] = @Subject 
			    ,[Body] = @Body 
			    ,[HashTags] = @HashTags
			WHERE TenantTemplateTxnId = @TenantTemplateTxnId
			END;
	SELECT @TenantTemplateTxnId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


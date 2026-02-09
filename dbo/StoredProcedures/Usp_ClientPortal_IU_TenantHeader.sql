
CREATE PROCEDURE [Usp_ClientPortal_IU_TenantHeader]
-- =============================================
-- Author:		suchit khunt
-- Create date: 20 12 2023
-- Description:	iu tenant header
-- ============================================= 
@TenantHeaderId AS int = NULL,
@TenantMasterId AS int = NULL,
@Header AS nvarchar(max) = NULL, 
@UserId AS int= NULL,
@Title AS nvarchar(2000) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 IF EXISTS (SELECT TOP 1 * FROM TenantHeader WITH(NOLOCK) WHERE TenantHeaderId = @TenantHeaderId)
			BEGIN 
				UPDATE [dbo].[TenantHeader]
				   SET [Header] = @Header
				      ,[UpdatedDate] = GETDATE()
				      ,[UpdatedBy] = @UserId
					  ,[Title] = @Title
				 WHERE TenantHeaderId = @TenantHeaderId;
			END;
		ELSE
			BEGIN  
				INSERT INTO [dbo].[TenantHeader] 
				           ([TenantMasterId]
				           ,[Header]
						   ,[Title]
				           ,[CreatedDate]
				           ,[CreatedBy])
				     VALUES
				           (@TenantMasterId 
				           ,@Header 
						   ,@Title
				           ,GETDATE()
				           ,@UserId);
				SET @TenantHeaderId = IDENT_CURRENT('TenantHeader');
			END;

			SELECT @TenantHeaderId;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO





CREATE PROCEDURE [Usp_SC_IU_HashTagMaster]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 25-06-2024 
-- =============================================
@HashTagMasterId AS INT = 0,
@TenantTemplateTypeId AS INT = 0,
@Name AS nvarchar(250) = NULL,
@Description AS nvarchar(2000) = NULL,
@IsActive AS BIT = 0,
@UserId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1 * FROM HashTagMaster WITH(NOLOCK) WHERE HashTagMasterId = @HashTagMasterId)
		BEGIN
			BEGIN TRANSACTION;
				INSERT INTO [dbo].[HashTagMaster]
					([TenantTemplateTypeId]
					,[Name]
					,[Description]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate] )
				VALUES
					(@TenantTemplateTypeId
					,@Name
					,@Description
					,@IsActive
					,@UserId
					,GETDATE())
			COMMIT TRANSACTION;
			SET @HashTagMasterId = IDENT_CURRENT('HashTagMaster');
		END;
		ELSE
		BEGIN
			BEGIN TRANSACTION;
				UPDATE [dbo].[HashTagMaster]
				  SET [TenantTemplateTypeId] = @TenantTemplateTypeId
				     ,[Name] = @Name
				     ,[Description] = @Description
				     ,[IsActive] = @IsActive
				     ,[UpdatedBy] = @UserId
				     ,[UpdatedDate] = GETDATE()
				WHERE HashTagMasterId = @HashTagMasterId;
			COMMIT TRANSACTION;		
		END;

		SELECT @HashTagMasterId;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


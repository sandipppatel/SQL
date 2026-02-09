-- =============================================
-- Author		: Brijesh Kumar
-- Create date	: 07/12/2023
-- Description	: Insert/Update Application Configuration (Replicated from colorskit db)
-- =============================================
CREATE PROCEDURE [usp_Insert_Update_ApplicationConfiguration] @AppConfigId INT = 0
	,@DataSource VARCHAR(100) = ''
	,@DataUsername VARCHAR(100) = ''
	,@DataPassword VARCHAR(100) = ''
	,@DataCatalog VARCHAR(100) = ''
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @ID INT = 0

	BEGIN TRY
	BEGIN TRANSACTION
		IF NOT EXISTS (
				SELECT 1
				FROM ApplicationConfiguration WITH(NOLOCK)
				WHERE AppConfigId = @AppConfigId
				OR DataCatalog = @DataCatalog
				)
		BEGIN
			INSERT INTO ApplicationConfiguration (
				DataSource
				,DataUsername
				,DataPassword
				,DataCatalog
				,AppConString
				)
			VALUES (
				@DataSource
				,@DataUsername
				,@DataPassword
				,@DataCatalog
				,''
				)

			SET @ID = SCOPE_IDENTITY()
		END
		ELSE
		BEGIN
			UPDATE ApplicationConfiguration
			SET DataSource = @DataSource
				,DataUsername = @DataUsername
				,DataPassword = @DataPassword
				,DataCatalog = @DataCatalog
			WHERE AppConfigId = @AppConfigId
			SET @ID =@AppConfigId
		END

		SELECT @ID
		COMMIT TRANSACTION
	END TRY

	BEGIN CATCH
		IF @@TRANCOUNT > 0
		ROLLBACK TRANSACTION

	EXEC uspErrorHandling
	END CATCH;
END

GO


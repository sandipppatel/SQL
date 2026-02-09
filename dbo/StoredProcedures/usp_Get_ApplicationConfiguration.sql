-- =============================================
-- Author:		Brijesh Kumar
-- Create date: 07/12/2023
--Description: Replicated from colorskit db 
-- =============================================
CREATE PROCEDURE [usp_Get_ApplicationConfiguration] @AppConfigId INT = 0
AS
BEGIN
	BEGIN TRY
		BEGIN TRANSACTION

		SET NOCOUNT ON;

		IF (
				(
					SELECT COUNT(*)
					FROM ApplicationConfiguration WITH (NOLOCK)
					WHERE AppConfigId = @AppConfigId
					) > 0
				)
		BEGIN
			SELECT DataSource
				,DataUsername
				,DataPassword
				,DataCatalog
			FROM ApplicationConfiguration WITH (NOLOCK)
			WHERE AppConfigId = @AppConfigId
		END

		COMMIT TRANSACTION
	END TRY

	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION
			EXEC dbo.uspErrorHandling
	END CATCH
END

GO


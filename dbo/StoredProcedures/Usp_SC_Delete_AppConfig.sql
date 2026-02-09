
CREATE PROCEDURE [Usp_SC_Delete_AppConfig]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 18 APR 2024
	-- Description	: Get App config for update
	-- Parameters	: Exec [Usp_SC_Delete_AppConfig] 1
	-- =============================================
@KeyID INT =NULL
AS
BEGIN
	BEGIN TRY
		DELETE
		FROM AppConfig  
		WHERE KeyID=@KeyID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


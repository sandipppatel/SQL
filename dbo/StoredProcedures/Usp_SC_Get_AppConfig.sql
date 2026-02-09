
CREATE PROCEDURE [Usp_SC_Get_AppConfig]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 05/11/2022
	-- Description	: Get App config for update
	-- Parameters	: Exec [Usp_SC_Get_AppConfig] 1
	-- =============================================
@KeyID INT =NULL
AS
BEGIN
	BEGIN TRY

		SELECT KeyID
			,KeyText
			,KeyValue
			,Description
			,ClientID
			,CompanyID			
		FROM AppConfig AC WITH(NOLOCK) 
		WHERE KeyID=@KeyID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_Client_SubClient]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Get All Record of dbo.SubClient
	--Parameters	: Exec [usp_GetAll_Client_SubClient] 
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT SubClientID
			,SubClientDescription
			,ClientID
			,SubClientCode			
		FROM SubClient WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND  ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


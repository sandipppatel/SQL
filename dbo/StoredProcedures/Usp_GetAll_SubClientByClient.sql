

CREATE PROCEDURE [Usp_GetAll_SubClientByClient]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: Get All Record of dbo.SubClient
	--Parameters	: Exec [Usp_GetAll_SubClient] 
	-- =============================================
	@ClientID INT = 1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT SubClientID
			,SubClientDescription
			,ClientID
			,SubClientCode			
		FROM SubClient WITH (NOLOCK)
		WHERE ClientID=@ClientID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


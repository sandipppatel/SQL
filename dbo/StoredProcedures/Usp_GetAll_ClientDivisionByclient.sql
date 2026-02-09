

CREATE PROCEDURE [Usp_GetAll_ClientDivisionByclient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 03-10-2017
	-- Description	: Get All Record of dbo.ClientDivision
	--Parameters	: Exec [Usp_GetAll_ClientDivisionByclient] 
	-- =============================================
	@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDivisionID
				,DivisionTypeText
				,ClientID				
		FROM ClientDivision
		WHERE ClientId=@ClientID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


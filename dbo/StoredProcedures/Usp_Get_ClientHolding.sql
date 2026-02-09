

CREATE PROCEDURE [Usp_Get_ClientHolding]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: ClientHolding
	--Parameters	: Exec [Usp_Get_ClientHolding] @ClientID=1
	-- =============================================
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientID
			,ResourceCoordinatorID
			,AccountManagerID
			,TeamLeadID
			,BusinessDevelopmentManagerID
		FROM ClientHolding WITH (NOLOCK)
		WHERE ClientID = @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


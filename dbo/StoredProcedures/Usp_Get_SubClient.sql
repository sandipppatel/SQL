

CREATE PROCEDURE [Usp_Get_SubClient]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: SubClient for individual SubClientID
	--Parameters	: Exec [Usp_Get_SubClient] @SubClientID=1
	-- =============================================
	@SubClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SubClientID
			,SubClientDescription
			,ClientID
			,SubClientCode
		FROM SubClient WITH (NOLOCK)
		WHERE SubClientID = @SubClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


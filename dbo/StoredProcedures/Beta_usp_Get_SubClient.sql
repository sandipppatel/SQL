

CREATE PROCEDURE [Beta_usp_Get_SubClient]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: SubClient for individual SubClientID
	--Parameters	: Exec [Usp_Get_SubClient] @SubClientID=1
	-- =============================================
	@CompanyID tinyint=1
	,@SubClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SubClientID
			,SubClientDescription
			,ClientID
			,SubClientCode
		FROM SubClient WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND SubClientID = @SubClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


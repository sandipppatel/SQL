

CREATE PROCEDURE [Beta_Usp_Get_ClientDivision]
	-- =============================================
	-- Author		: SHAILESH DESAI
	-- Create date	: 08-Oct-2018
	-- Description	: ClientDivision for individual ClientDivisionID
	--Parameters	: Exec [Beta_Usp_Get_ClientDivision] @ClientDivisionID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@ClientDivisionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDivisionID
			,DivisionTypeText
			,ClientID						
		FROM ClientDivision CD WITH (NOLOCK)
		WHERE ClientDivisionID = @ClientDivisionID AND CD.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


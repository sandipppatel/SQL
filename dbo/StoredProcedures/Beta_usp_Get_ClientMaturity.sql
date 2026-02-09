

CREATE PROCEDURE [Beta_usp_Get_ClientMaturity]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: ClientMaturity for individual ClientMaturityID
	--Parameters	: Exec [usp_Get_ClientMaturity] @ClientMaturityID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientMaturityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientMaturityID
			,MaturityText
			,MaturityValue
			,MaturityDescription
		FROM ClientMaturity WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ClientMaturityID = @ClientMaturityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


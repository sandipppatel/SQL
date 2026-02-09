

CREATE PROCEDURE [usp_Get_ClientMaturity]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 19-10-2016
	-- Description	: ClientMaturity for individual ClientMaturityID
	--Parameters	: Exec [usp_Get_ClientMaturity] @ClientMaturityID=1
	-- =============================================
	@ClientMaturityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientMaturityID
			,MaturityText
			,MaturityValue
			,MaturityDescription
		FROM ClientMaturity WITH (NOLOCK)
		WHERE ClientMaturityID = @ClientMaturityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


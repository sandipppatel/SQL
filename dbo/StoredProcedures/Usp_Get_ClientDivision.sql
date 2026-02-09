

CREATE PROCEDURE [Usp_Get_ClientDivision]
	-- =============================================
	-- Author		: SANDIP PATEL
	-- Create date	: 03-Oct-17
	-- Description	: ClientDivision for individual ClientDivisionID
	--Parameters	: Exec [Usp_Get_ClientDivision] @ClientDivisionID=1
	-- =============================================
	@ClientDivisionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDivisionID
			,DivisionTypeText
			,ClientID
						
		FROM ClientDivision WITH (NOLOCK)
		WHERE ClientDivisionID = @ClientDivisionID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


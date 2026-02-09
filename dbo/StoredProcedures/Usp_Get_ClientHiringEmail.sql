CREATE PROCEDURE [Usp_Get_ClientHiringEmail]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 25-Jan-16
	-- Description	: ClientHiringEmail for individual ClientHiringEmailID
	--Parameters	: Exec [Usp_Get_ClientHiringEmail] @ClientHiringEmailID=1
	-- =============================================
	@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientHiringEmailID
			,ClientID
			,HiringEmailText
		FROM ClientHiringEmail WITH (NOLOCK)
		WHERE ClientID = @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


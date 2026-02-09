

CREATE PROCEDURE [Beta_usp_Get_ClientHiringEmail]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: ClientHiringEmail for individual ClientHiringEmailID
	--Parameters	: Exec [Usp_Get_ClientHiringEmail] @ClientHiringEmailID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientHiringEmailID
			,ClientID
			,HiringEmailText
		FROM ClientHiringEmail WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND ClientID = @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


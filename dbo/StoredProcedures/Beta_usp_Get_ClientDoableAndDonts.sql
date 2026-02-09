

CREATE PROCEDURE [Beta_usp_Get_ClientDoableAndDonts]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: ClientDoableAndDonts for individual 
	--Parameters	: Exec [usp_Get_ClientDoableAndDonts] @ClientDoableAndDontsID = 1
	-- =============================================
	@CompanyID tinyint=1
	,@ClientDoableAndDontsID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDoableAndDontsID,ClientID,Note,CreatedBy,CurrentDate,IsDoable
			FROM ClientDoableAndDonts
				WHERE CompanyID=@CompanyID AND ClientDoableAndDontsID = @ClientDoableAndDontsID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


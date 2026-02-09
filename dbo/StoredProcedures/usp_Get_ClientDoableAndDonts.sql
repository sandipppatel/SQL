

CREATE PROCEDURE [usp_Get_ClientDoableAndDonts]
	-- =============================================
	-- Author: SANDIP PATEL
	-- Create date	: 18-05-2016
	-- Description	: ClientDoableAndDonts for individual 
	--Parameters	: Exec [usp_Get_ClientDoableAndDonts] @ClientDoableAndDontsID = 1
	-- =============================================
	@ClientDoableAndDontsID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientDoableAndDontsID,ClientID,Note,CreatedBy,CurrentDate,IsDoable
		FROM ClientDoableAndDonts
		WHERE ClientDoableAndDontsID = @ClientDoableAndDontsID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


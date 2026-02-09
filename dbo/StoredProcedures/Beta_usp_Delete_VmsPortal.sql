


CREATE PROCEDURE [Beta_usp_Delete_VmsPortal]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-Aug-2020
	-- Description	: Delete ClientPortalMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_VmsPortal] 1,1	
	-- =============================================
	@CompanyID tinyint=1
	,@ClientPortalID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ClientPortalMaster
				WHERE ClientPortalID = @ClientPortalID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ClientPortalMaster
			WHERE ClientPortalID = @ClientPortalID AND CompanyID=@CompanyID

			SET @ID = @ClientPortalID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO


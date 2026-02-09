

CREATE PROCEDURE [Beta_Usp_Delete_PortalNameMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete PortalNameMaster for individual 
	--Parameters	: Exec [Usp_Delete_PortalNameMaster] @PortalNameID=23435
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@PortalNameID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM PortalNameMaster
				WHERE PortalNameID = @PortalNameID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM PortalNameMaster
			WHERE PortalNameID = @PortalNameID AND CompanyID=@CompanyID

			SET @ID = @PortalNameID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO


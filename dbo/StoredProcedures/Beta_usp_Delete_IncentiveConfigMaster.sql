


CREATE PROCEDURE [Beta_usp_Delete_IncentiveConfigMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 10-09-2019
	-- Description	: Delete IncentiveConfigMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_IncentiveConfigMaster] @IncentiveConfigID=23435
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@IncentiveConfigID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveConfigMaster  WITH (NOLOCK) 
				WHERE IncentiveConfigID = @IncentiveConfigID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IncentiveConfigMaster
			WHERE IncentiveConfigID = @IncentiveConfigID AND CompanyID=@CompanyID

			SET @ID = @IncentiveConfigID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_Delete_RegionMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete RegionMaster for individual 
	--Parameters	: Exec [[usp_Delete_RegionMaster]] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@RegionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM RegionMaster WITH (NOLOCK)
				WHERE RegionID = @RegionID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM RegionMaster
			WHERE RegionID = @RegionID AND CompanyID=@CompanyID

			SET @ID = @RegionID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO


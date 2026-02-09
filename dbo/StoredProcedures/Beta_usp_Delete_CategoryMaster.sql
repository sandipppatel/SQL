

CREATE PROCEDURE [Beta_usp_Delete_CategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete CategoryMaster for individual 
	--Parameters	: Exec [Usp_Delete_CategoryMaster] @CategoryID=678
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@CategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CategoryMaster
				WHERE CategoryID = @CategoryID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM CategoryMaster
			WHERE CategoryID = @CategoryID AND CompanyID=@CompanyID

			SET @ID = @CategoryID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO


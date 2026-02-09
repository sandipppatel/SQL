

CREATE PROCEDURE [Beta_usp_Delete_BusinessTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete BusinessTypeMaster for individual 
	--Parameters	: Exec [Usp_Delete_BusinessTypeMaster] @BusinessTypeID=23435
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@BusinessTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM BusinessTypeMaster
				WHERE BusinessTypeID = @BusinessTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM BusinessTypeMaster
			WHERE BusinessTypeID = @BusinessTypeID AND CompanyID=@CompanyID

			SET @ID = @BusinessTypeID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO


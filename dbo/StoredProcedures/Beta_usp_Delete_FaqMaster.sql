
CREATE PROCEDURE [Beta_usp_Delete_FaqMaster]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 16-03-2020
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompnayID TINYINT=0
	,@FaqID INT = 0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM FaqMaster
				WHERE FaqID = @FaqID
				)
		BEGIN
			DELETE
			FROM FaqMaster
			WHERE FaqID = @FaqID

			SET @ID = @FaqID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO




CREATE PROCEDURE [usp_Delete_ScoreCardCategory]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 25-10-2016
	-- Description	: Delete ScoreCardCategory for individual 
	--Parameters	: Exec [Usp_Delete_ScoreCardCategory ] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ScoreCardCategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ScoreCardCategory WITH (NOLOCK)
				WHERE ScoreCardCategoryID = @ScoreCardCategoryID
				)
		BEGIN
			DELETE From ScoreCardCalculation
			where ScoreCardCategoryID = @ScoreCardCategoryID

			DELETE
			FROM ScoreCardCategory
			WHERE ScoreCardCategoryID = @ScoreCardCategoryID

			SET @ID = @ScoreCardCategoryID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO


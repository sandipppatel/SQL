

CREATE PROCEDURE [Beta_usp_Delete_ScoreCardCategory]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete ScoreCardCategory for individual 
	--Parameters	: Exec [Usp_Delete_ScoreCardCategory ] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ScoreCardCategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ScoreCardCategory WITH (NOLOCK)
				WHERE ScoreCardCategoryID = @ScoreCardCategoryID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE From ScoreCardCalculation
			where ScoreCardCategoryID = @ScoreCardCategoryID AND CompanyID=@CompanyID

			DELETE
			FROM ScoreCardCategory
			WHERE ScoreCardCategoryID = @ScoreCardCategoryID AND CompanyID=@CompanyID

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


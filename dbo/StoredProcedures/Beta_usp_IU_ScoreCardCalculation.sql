

CREATE PROCEDURE [Beta_usp_IU_ScoreCardCalculation]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update ScoreCardCalculation  
/* 
	Parameters	: Exec [Usp_IU_ScoreCardCalculation] 
					@ScoreCardCategoryID INT=0
					,@SCCalculation VARCHAR(max) = ''
					,@SCGoals NUMERIC(5,2) = 0
					,@SCPoints NUMERIC(5,2) = 0
					,@ScoreCardCalculationID INT = 0
*/
-- =============================================
	@ScoreCardCategoryID INT=0
	,@SCCalculation VARCHAR(max) = ''
	,@SCGoals NUMERIC(5,2) = 0
	,@SCPoints NUMERIC(5,2) = 0
	,@ScoreCardCalculationID INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ScoreCardCalculationID=0 OR
				NOT EXISTS (
					SELECT 1
					FROM ScoreCardCalculation WITH (NOLOCK)
					WHERE ScoreCardCalculationID = @ScoreCardCalculationID
					)
				)
		BEGIN
			INSERT INTO [dbo].ScoreCardCalculation (
				ScoreCardCategoryID
				,SCCalculation
				,SCGoals
				,SCPoints
				,CompanyID 
				)
			VALUES (
				@ScoreCardCategoryID
				,RTRIM(LTRIM(@SCCalculation))
				,@SCGoals
				,@SCPoints
				,@CompanyID )
			SET @ID = IDENT_CURRENT('ScoreCardCalculation')
		END
		ELSE
		BEGIN
			UPDATE [dbo].ScoreCardCalculation
			SET ScoreCardCategoryID = @ScoreCardCategoryID
			   ,SCCalculation=RTRIM(LTRIM(@SCCalculation))
			   ,SCGoals = @SCGoals
			   ,SCPoints = @SCPoints
			   ,CompanyID=@CompanyID
			WHERE ScoreCardCalculationID = @ScoreCardCalculationID

			SET @ID = @ScoreCardCalculationID
		END

		SELECT @ID

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


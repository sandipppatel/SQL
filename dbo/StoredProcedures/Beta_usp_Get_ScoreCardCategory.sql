CREATE PROCEDURE [Beta_usp_Get_ScoreCardCategory]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 25-10-2016
	-- Description	: ScoreCardCategory for individual ScoreCardCategoryID
	--Parameters	: Exec [usp_Get_ScoreCardCategory] @ScoreCardCategoryID=1
	-- =============================================
	@ScoreCardCategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT SC.ScoreCardCategoryID
			,ClientID
			,SCCategory
			,SCCDescription
			,SCC.SCCalculation
			,SCC.SCGoals
			,SCC.SCPoints
			,SCC.ScoreCardCalculationID
			--,COUNT(0) OVER () AS TotalCount
		FROM ScoreCardCategory SC WITH (NOLOCK) LEFT JOIN 
			ScoreCardCalculation SCC ON SC.ScoreCardCategoryID = SCC.ScoreCardCategoryID
		WHERE SC.ScoreCardCategoryID = @ScoreCardCategoryID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


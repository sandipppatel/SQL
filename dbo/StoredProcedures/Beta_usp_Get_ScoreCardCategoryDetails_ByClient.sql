


CREATE PROCEDURE [Beta_usp_Get_ScoreCardCategoryDetails_ByClient]
	-- =============================================
	-- Author: Sweta 
	-- Create date	: 25-08-2021
	-- Description	: ScoreCardCategory for individual Client
	--Parameters	: Exec [Beta_usp_Get_ScoreCardCategoryDetails_ByClient] 1,190
	-- =============================================
	@CompanyID TINYINT=0
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF EXISTS (SELECT 1 FROM ScoreCardCategory WITH(NOLOCK) WHERE ClientID=@ClientID)
		BEGIN

		SELECT DISTINCT SC.ScoreCardCategoryID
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
		WHERE SC.ClientID = @ClientID
	END
	ELSE
		BEGIN
			SELECT DISTINCT SC.ScoreCardCategoryID
			,@ClientID as ClientID
			,SCCategory
			,SCCDescription
			,SCC.SCCalculation
			,SCC.SCGoals
			,SCC.SCPoints
			,SCC.ScoreCardCalculationID
			--,COUNT(0) OVER () AS TotalCount
		FROM ScoreCardCategory SC WITH (NOLOCK) LEFT JOIN 
			ScoreCardCalculation SCC ON SC.ScoreCardCategoryID = SCC.ScoreCardCategoryID
		WHERE SC.ClientID = 39
		END

		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


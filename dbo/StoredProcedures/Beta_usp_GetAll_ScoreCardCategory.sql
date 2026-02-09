

CREATE PROCEDURE [Beta_usp_GetAll_ScoreCardCategory]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.ScoreCardCategory
	--Parameters	: Exec [Usp_GetAll_ScoreCardCategory] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'ClientName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ScoreCardCategory
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SC.ScoreCardCategoryID
			,SC.ClientID
			,SCCategory
			,SCCDescription
			,CM.ClientName
			,SCC.SCCalculation
			,SCC.SCGoals
			,SCC.SCPoints
			,SCC.ScoreCardCalculationID
			,COUNT(0) OVER () AS TotalCount
		FROM ScoreCardCategory SC WITH (NOLOCK) 
		LEFT JOIN ClientMaster CM WITH (NOLOCK) ON SC.ClientID = CM.ClientID
		LEFT JOIN  ScoreCardCalculation SCC WITH (NOLOCK) ON SC.ScoreCardCategoryID = SCC.ScoreCardCategoryID
		WHERE sc.CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CM.ClientName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ScoreCardCategoryID'
					AND @SortBy = 0
					THEN SC.ScoreCardCategoryID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ScoreCardCategoryID'
					AND @SortBy = 1
					THEN SC.ScoreCardCategoryID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SCCategory'
					AND @SortBy = 0
					THEN SCCategory
				END ASC
			,CASE 
				WHEN @OrderBy = 'SCCategory'
					AND @SortBy = 1
					THEN SCCategory
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 0
					THEN CM.ClientName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientName'
					AND @SortBy = 1
					THEN CM.ClientName
				END DESC
			 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


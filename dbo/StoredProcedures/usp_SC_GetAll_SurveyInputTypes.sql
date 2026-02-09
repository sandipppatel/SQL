


CREATE PROCEDURE [usp_SC_GetAll_SurveyInputTypes]
	-- =============================================
	-- Author		: Ravisha
	-- Create date	: 08-Feb-2024
	-- Description	: Get All Record of dbo.SurveyInputTypes
	--Parameters	: Exec usp_SC_GetAll_SurveyInputTypes
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SurveyInputTypeName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@SurveySectionMasterId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SurveyInputTypes WITH (NOLOCK)
			END

		DECLARE @firstRecord INT,@CompanyId INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
		IF (@SurveySectionMasterId = 0 OR @SurveySectionMasterId IS NULL)
		BEGIN
			SET @CompanyId = 0;
		END
		ELSE
		BEGIN
			SET @CompanyId = (SELECT CompanyId FROM SurveySectionMaster WITH(NOLOCK) WHERE SurveySectionMasterId = @SurveySectionMasterId);
		END

		SELECT SurveyInputTypeID
			,SurveyInputTypeName
			,CompanyId
			,COUNT(0) OVER () AS TotalCount
		FROM SurveyInputTypes WITH (NOLOCK)
		WHERE ((@CompanyID <> 0 AND CompanyID = @CompanyId) OR (@CompanyID = 0 AND 1 = 1))		
			AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SurveyInputTypeName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SurveyInputTypeID'
					AND @SortBy = 0
					THEN SurveyInputTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveyInputTypeID'
					AND @SortBy = 1
					THEN SurveyInputTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SurveyInputTypeName'
					AND @SortBy = 0
					THEN SurveyInputTypeName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveyInputTypeName'
					AND @SortBy = 1
					THEN SurveyInputTypeName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


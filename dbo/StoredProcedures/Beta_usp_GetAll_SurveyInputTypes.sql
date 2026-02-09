

CREATE PROCEDURE [Beta_usp_GetAll_SurveyInputTypes]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 26-12-2016
	-- Description	: Get All Record of dbo.SurveyInputTypes
	--Parameters	: Exec [Usp_GetAll_SurveyInputTypes] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SurveyInputTypeName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID TINYINT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SurveyInputTypes WITH (NOLOCK) where CompanyID = @CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SurveyInputTypeID
			,SurveyInputTypeName
			,COUNT(0) OVER () AS TotalCount
		FROM SurveyInputTypes WITH (NOLOCK)
		WHERE (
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
				)
				AND CompanyID=@CompanyID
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


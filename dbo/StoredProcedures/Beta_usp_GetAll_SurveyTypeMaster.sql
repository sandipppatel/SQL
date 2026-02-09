CREATE PROCEDURE [dbo].[Beta_usp_GetAll_SurveyTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 03/19/2019
	-- Description	: Get All Record of dbo.SurveyTypes
	--Parameters	: Exec [Beta_usp_GetAll_SurveyTypeMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SurveyTypeID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@CompanyID TINYINT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = COUNT(0)
				FROM SurveyTypeMaster WITH (NOLOCK) WHERE CompanyID = @CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT [SurveyTypeMasterId] as SurveyTypeID
			,SurveyTypeName as SurveyTypeText
			,null SurveyActionID
			,COUNT(0) OVER () AS TotalCount
		FROM SurveyTypeMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SurveyTypeName LIKE '%' + @SearchString + '%'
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
				WHEN @OrderBy = 'SurveyTypeID'
					AND @SortBy = 0
					THEN [SurveyTypeMasterId]
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveyTypeID'
					AND @SortBy = 1
					THEN [SurveyTypeMasterId]
				END DESC
			,CASE 
				WHEN @OrderBy = 'SurveyTypeText'
					AND @SortBy = 0
					THEN SurveyTypeName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SurveyTypeText'
					AND @SortBy = 1
					THEN SurveyTypeName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

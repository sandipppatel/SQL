


CREATE PROCEDURE [Beta_usp_GetAll_IntensityType]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Get All Record of dbo.IntensityType
	-- Parameters	: Exec [usp_GetAll_IntensityType] 1,0,'Sub','IntensityType',0
	-- =============================================
	-- Parameters for IntensityType Table
@CompanyID TINYINT=1
,@PageNo INT = 1
,@PageSize INT = 0
,@SearchString VARCHAR(100) = NULL
,@OrderBy VARCHAR(20) = 'IntensityType'
,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.IntensityType WITH (NOLOCK) 
				WHERE CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT IntensityTypeID
			,IntensityTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.IntensityType WITH (NOLOCK) 
		WHERE CompanyID=@CompanyID AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND IntensityTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'IntensityTypeText'
					AND @SortBy = 0
					THEN IntensityTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'IntensityTypeText'
					AND @SortBy = 1
					THEN IntensityTypeText
				END DESC
			,CASE 
				WHEN @OrderBy = 'IntensityTypeID'
					AND @SortBy = 0
					THEN IntensityTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'IntensityTypeID'
					AND @SortBy = 1
					THEN IntensityTypeID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


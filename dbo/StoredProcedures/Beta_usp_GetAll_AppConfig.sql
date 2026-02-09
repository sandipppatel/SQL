

CREATE PROCEDURE [Beta_usp_GetAll_AppConfig]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 21-01-2016
	-- Description	: Get All Record of dbo.AppConfig
	--Parameters	: Exec [Usp_GetAll_AppConfig] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'CompanyName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM AppConfig WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT KeyID
			,KeyText
			,KeyValue
			,AC.CompanyID
			,CM.CompanyName
			,COUNT(0) OVER () AS TotalCount
		FROM AppConfig AC WITH (NOLOCK)
			inner join CompanyMaster CM WITH(NOLOCK) 
				ON CM.CompanyID=AC.CompanyID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND KeyText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'KeyText'
					AND @SortBy = 0
					THEN KeyText
				END ASC
			,CASE 
				WHEN @OrderBy = 'KeyText'
					AND @SortBy = 1
					THEN KeyText
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 0
					THEN CM.CompanyName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 1
					THEN CM.CompanyName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


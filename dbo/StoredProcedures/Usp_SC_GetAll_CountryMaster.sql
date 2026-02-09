

CREATE PROCEDURE [Usp_SC_GetAll_CountryMaster]
	-- =============================================
	-- Author		: Sunil Patel
	-- Create date	: 18th April 2022
	-- Description	: Get All Record of dbo.CountryMaster
	-- Parameters	: Exec [Usp_SC_GetAll_CountryMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for CountryMaster Table
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'CountryName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.CountryMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CountryID
			,CountryName
			,CountryShortName
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.CountryMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CountryName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 0
					THEN CountryName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 1
					THEN CountryName
				END DESC
			,CASE 
				WHEN @OrderBy = 'CountryID'
					AND @SortBy = 0
					THEN CountryID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CountryID'
					AND @SortBy = 1
					THEN CountryID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


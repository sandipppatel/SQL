CREATE PROCEDURE [Beta_usp_GetAll_CategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017	
	-- Description	: Get All Record of dbo.CategoryMaster
	--Parameters	: Exec [Usp_GetAll_CategoryMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'CategoryName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CategoryMaster CM WITH(NOLOCK) WHERE CM.CompanyID=@CompanyID 
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CategoryID
			,CategoryName
			,CC.ClubName
			,COUNT(0) over() AS TotalCount

		FROM CategoryMaster CM WITH(NOLOCK)
		LEFT JOIN ClubMaster CC WITH(NOLOCK)
			ON CC.ClubID=CM.ClubID
		WHERE CM.CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CategoryName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'CategoryID'
					AND @SortBy = 0
					THEN CategoryID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CategoryID'
					AND @SortBy = 1
					THEN CategoryID
				END DESC
			,CASE 
				WHEN @OrderBy = 'CategoryName'
					AND @SortBy = 0
					THEN CategoryName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CategoryName'
					AND @SortBy = 1
					THEN CategoryName
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClubName'
					AND @SortBy = 0
					THEN ClubName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClubName'
					AND @SortBy = 1
					THEN ClubName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


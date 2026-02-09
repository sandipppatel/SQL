CREATE PROCEDURE [Beta_usp_GetAll_CategoryMasterForReqlisting]
	-- =============================================
	-- Author		: Apeksha Patel
	-- Create date	: 11-June-2020	
	-- Description	: Get All Record of dbo.CategoryMaster
	--Parameters	: Exec [Beta_usp_GetAll_CategoryMasterForReqlisting] 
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
			FROM CategoryMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CategoryID
			,CategoryName
			,COUNT(0) over() AS TotalCount
			,CategoryShortName
		FROM CategoryMaster
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CategoryShortName LIKE '%' + @SearchString + '%'
				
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
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


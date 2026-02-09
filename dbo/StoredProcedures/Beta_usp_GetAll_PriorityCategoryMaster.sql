CREATE PROCEDURE [Beta_usp_GetAll_PriorityCategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 03/12/2021	
	-- Description	: Get All Record of dbo.PriorityCategoryMaster
	--Parameters	: Exec [Usp_GetAll_PriorityCategoryMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PriorityCategoryName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM PriorityCategoryMaster CM WITH(NOLOCK) WHERE CM.CompanyID=@CompanyID 
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PriorityCategoryID
			,PriorityCategoryName
			,COUNT(0) over() AS TotalCount
		FROM PriorityCategoryMaster CM WITH(NOLOCK)		
		WHERE CM.CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND PriorityCategoryName LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'PriorityCategoryID'
					AND @SortBy = 0
					THEN PriorityCategoryID
				END ASC
			,CASE 
				WHEN @OrderBy = 'PriorityCategoryID'
					AND @SortBy = 1
					THEN PriorityCategoryID
				END DESC
			,CASE 
				WHEN @OrderBy = 'PriorityCategoryName'
					AND @SortBy = 0
					THEN PriorityCategoryName
				END ASC
			,CASE 
				WHEN @OrderBy = 'PriorityCategoryName'
					AND @SortBy = 1
					THEN PriorityCategoryName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


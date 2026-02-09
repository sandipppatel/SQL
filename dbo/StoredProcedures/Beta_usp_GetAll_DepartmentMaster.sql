

CREATE PROCEDURE [Beta_usp_GetAll_DepartmentMaster]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 09/22/2017
	-- Description	: Get All Record of dbo.DepartmentMaster
	--Parameters	: Exec [Usp_GetAll_DepartmentMaster] 
	-- =============================================
	@CompanyID TINYINT=NULL
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DepartmentName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM DepartmentMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT DepartmentID
			,DepartmentName
			,DepartmentDescription
			,COUNT(0) OVER () AS TotalCount
		FROM DepartmentMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND DepartmentName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'DepartmentID'
					AND @SortBy = 0
					THEN DepartmentID
				END ASC
			,CASE 
				WHEN @OrderBy = 'DepartmentID'
					AND @SortBy = 1
					THEN DepartmentID
				END DESC
			,CASE 
				WHEN @OrderBy = 'DepartmentName'
					AND @SortBy = 0
					THEN DepartmentName
				END ASC
			,CASE 
				WHEN @OrderBy = 'DepartmentName'
					AND @SortBy = 1
					THEN DepartmentName
				END DESC
			,CASE 
				WHEN @OrderBy = 'DepartmentDescription'
					AND @SortBy = 0
					THEN DepartmentDescription
				END ASC
			,CASE 
				WHEN @OrderBy = 'DepartmentDescription'
					AND @SortBy = 1
					THEN DepartmentDescription
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


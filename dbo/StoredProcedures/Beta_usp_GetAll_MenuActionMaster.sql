CREATE PROCEDURE [Beta_usp_GetAll_MenuActionMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 21-01-2016
	-- Description	: Get All Record of dbo.MenuActionMaster
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'MenuActionName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM MenuActionMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT MenuActionID
			,MenuActionName
			,COUNT(0) OVER () AS TotalCount
		FROM MenuActionMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MenuActionName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'MenuActionID'
					AND @SortBy = 0
					THEN MenuActionID
				END ASC
			,CASE 
				WHEN @OrderBy = 'MenuActionID'
					AND @SortBy = 1
					THEN MenuActionID
				END DESC
			,CASE 
				WHEN @OrderBy = 'MenuActionName'
					AND @SortBy = 0
					THEN MenuActionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'MenuActionName'
					AND @SortBy = 1
					THEN MenuActionName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


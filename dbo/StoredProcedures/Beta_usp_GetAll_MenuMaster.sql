
CREATE PROCEDURE [Beta_usp_GetAll_MenuMaster]
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'MenuTitle'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM MenuMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		;WITH MyCTE AS ( 
			SELECT MenuID,MenuTitle,ParentID,MenuTitle as ParentTitle,[Description],ResourceKey FROM MenuMaster WHERE ParentID IS NULL 
				UNION ALL
				SELECT MM.MenuID,MM.MenuTitle,MM.ParentID,MyCTE.MenuTitle as ParentTitle,MM.[Description],MyCTE.ResourceKey FROM MenuMaster MM 
				INNER JOIN MyCTE ON MM.ParentID = MyCTE.MenuID
				WHERE MM.ParentID IS NOT NULL )
		SELECT MenuID,MenuTitle,ParentID,ParentTitle,Description,ResourceKey
		,COUNT(0) over() AS TotalCount
		FROM MyCTE
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MenuTitle LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'MenuID'
					AND @SortBy = 0
					THEN MenuID
				END ASC
			,CASE 
				WHEN @OrderBy = 'MenuID'
					AND @SortBy = 1
					THEN MenuID
				END DESC
			,CASE 
				WHEN @OrderBy = 'MenuTitle'
					AND @SortBy = 0
					THEN MenuTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'MenuTitle'
					AND @SortBy = 1
					THEN MenuTitle
				END DESC
			,CASE 
				WHEN @OrderBy = 'Description'
					AND @SortBy = 0
					THEN Description
				END ASC
			,CASE 
				WHEN @OrderBy = 'Description'
					AND @SortBy = 1
					THEN Description
				END DESC
			Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


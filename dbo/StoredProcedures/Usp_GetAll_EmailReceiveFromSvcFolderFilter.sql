CREATE PROCEDURE [Usp_GetAll_EmailReceiveFromSvcFolderFilter]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Get All Record of dbo.EmailReceiveFromSvcFolderFilter
	--Parameters	: Exec [Usp_GetAll_EmailReceiveFromSvcFolderFilter] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FolderFilterText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EmailReceiveFromSvcFolderFilter WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ff.FolderFilterID
			  ,ff.FolderFilterText
			  ,ff.EmailFolderID
			  ,fm.EmailFolderName
			,COUNT(0) OVER () AS TotalCount
		FROM EmailReceiveFromSvcFolderFilter ff WITH (NOLOCK)
			INNER JOIN EmailFolderMaster fm WITH (NOLOCK) 
			ON ff.EmailFolderID=fm.EmailFolderID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ff.FolderFilterText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'FolderFilterID'
					AND @SortBy = 0
					THEN ff.FolderFilterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'FolderFilterID'
					AND @SortBy = 1
					THEN ff.FolderFilterID
				END DESC
			,CASE 
				WHEN @OrderBy = 'FolderFilterText'
					AND @SortBy = 0
					THEN ff.FolderFilterText
				END ASC
			,CASE 
				WHEN @OrderBy = 'FolderFilterText'
					AND @SortBy = 1
					THEN ff.FolderFilterText
				END DESC
			,CASE 
				WHEN @OrderBy = 'EmailFolderName'
					AND @SortBy = 0
					THEN fm.EmailFolderName
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmailFolderName'
					AND @SortBy = 1
					THEN fm.EmailFolderName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


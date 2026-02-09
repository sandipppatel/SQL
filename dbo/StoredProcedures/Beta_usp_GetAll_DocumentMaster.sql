

CREATE PROCEDURE [Beta_usp_GetAll_DocumentMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.DocumentMaster
	--Parameters	: Exec [Usp_GetAll_DocumentMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DocumentName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM DocumentMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT DocumentID
			,DocumentName
			,COUNT(0) OVER () AS TotalCount
		FROM DocumentMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND DocumentName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'DocumentID'
					AND @SortBy = 0
					THEN DocumentID
				END ASC
			,CASE 
				WHEN @OrderBy = 'DocumentID'
					AND @SortBy = 1
					THEN DocumentID
				END DESC
			,CASE 
				WHEN @OrderBy = 'DocumentName'
					AND @SortBy = 0
					THEN DocumentName
				END ASC
			,CASE 
				WHEN @OrderBy = 'DocumentName'
					AND @SortBy = 1
					THEN DocumentName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


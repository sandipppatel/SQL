

CREATE PROCEDURE [Beta_usp_GetAll_MarkupTypeMaster]
	-- =============================================
	-- Author		: Sweta
	-- Create date	: 3-1-2020
	-- Description	: Get All Record of dbo.ClientMarkupTypeMaster
	--Parameters	: Exec [Beta_usp_GetAll_MarkupTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'MarkupTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ClientMarkupTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT MarkupTypeID
			,MarkupTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM ClientMarkupTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MarkupTypeText LIKE '%' + @SearchString + '%')
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'MarkupTypeID'
					AND @SortBy = 0
					THEN MarkupTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'MarkupTypeID'
					AND @SortBy = 1
					THEN MarkupTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'MarkupTypeText'
					AND @SortBy = 0
					THEN MarkupTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'MarkupTypeText'
					AND @SortBy = 1
					THEN MarkupTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO



CREATE PROCEDURE [Beta_usp_GetAll_BusinessTypeMaster]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06-09-2017
-- Description	: Get All Record of dbo.BusinessTypeMaster
--Parameters	: Exec [Usp_GetAll_BusinessTypeMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'BusinessTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM BusinessTypeMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT BusinessTypeID
			,BusinessTypeText
			,COUNT(0) over() AS TotalCount
		FROM BusinessTypeMaster
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND BusinessTypeText LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'BusinessTypeID'
					AND @SortBy = 0
					THEN BusinessTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'BusinessTypeID'
					AND @SortBy = 1
					THEN BusinessTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'BusinessTypeText'
					AND @SortBy = 0
					THEN BusinessTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'BusinessTypeText'
					AND @SortBy = 1
					THEN BusinessTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_FaqMaster]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16-03-2020
--Parameters	: Exec [Usp_GetAll_FaqMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FaqID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM FaqMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT FaqID
				,FaqQuestion
				,FaqAnswer
				,CompanyID
			,COUNT(0) over() AS TotalCount
		FROM FaqMaster
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FaqAnswer LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'FaqID'
					AND @SortBy = 0
					THEN FaqID
				END ASC
			,CASE 
				WHEN @OrderBy = 'FaqID'
					AND @SortBy = 1
					THEN FaqID
				END DESC
			,CASE 
				WHEN @OrderBy = 'FaqAnswer'
					AND @SortBy = 0
					THEN FaqAnswer
				END ASC
			,CASE 
				WHEN @OrderBy = 'FaqAnswer'
					AND @SortBy = 1
					THEN FaqAnswer
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


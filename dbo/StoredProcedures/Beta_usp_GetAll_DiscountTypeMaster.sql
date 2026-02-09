

CREATE PROCEDURE [Beta_usp_GetAll_DiscountTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.DiscountTypeMaster
	-- Parameters	: Exec [usp_GetAll_DiscountTypeMaster] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for DiscountTypeMaster Table
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(20) = 'DiscountTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.DiscountTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT DiscountTypeID
			,DiscountTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.DiscountTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND DiscountTypeText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'DiscountTypeText'
					AND @SortBy = 0
					THEN DiscountTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'DiscountTypeText'
					AND @SortBy = 1
					THEN DiscountTypeText
				END DESC
			,CASE 
				WHEN @OrderBy = 'DiscountTypeID'
					AND @SortBy = 0
					THEN DiscountTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'DiscountTypeID'
					AND @SortBy = 1
					THEN DiscountTypeID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


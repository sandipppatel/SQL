
CREATE PROCEDURE [Beta_usp_GetAll_ImpactMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 17-12-2019
	-- Description	: Get All Record of dbo.ImpactMaster
	--Parameters	: Exec [Beta_usp_GetAll_ImpactMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ImpactID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ImpactMaster WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ImpactID
			,Impact
			,Description
			,COUNT(0) over() AS TotalCount
		FROM ImpactMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND (Impact LIKE '%' + @SearchString + '%' OR Description LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ImpactID'
					AND @SortBy = 0
					THEN ImpactID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ImpactID'
					AND @SortBy = 1
					THEN ImpactID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Impact'
					AND @SortBy = 0
					THEN Impact
				END ASC
			,CASE 
				WHEN @OrderBy = 'Impact'
					AND @SortBy = 1
					THEN Impact
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


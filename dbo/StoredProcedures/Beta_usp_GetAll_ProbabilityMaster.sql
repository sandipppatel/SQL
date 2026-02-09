
CREATE PROCEDURE [Beta_usp_GetAll_ProbabilityMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 17-12-2019
	-- Description	: Get All Record of dbo.ProbabilityMaster
	--Parameters	: Exec [Beta_usp_GetAll_ProbabilityMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ProbabilityID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ProbabilityMaster WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ProbabilityID
			,Probability
			,Description
			,COUNT(0) over() AS TotalCount
		FROM ProbabilityMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Probability LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ProbabilityID'
					AND @SortBy = 0
					THEN ProbabilityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProbabilityID'
					AND @SortBy = 1
					THEN ProbabilityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Probability'
					AND @SortBy = 0
					THEN Probability
				END ASC
			,CASE 
				WHEN @OrderBy = 'Probability'
					AND @SortBy = 1
					THEN Probability
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_JobSearchPriorityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.JobSearchPriorityMaster
	--Parameters	: Exec [Usp_GetAll_JobSearchPriorityMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'JobSearchPriorityText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM JobSearchPriorityMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT JobSearchPriorityID
			,JobSearchPriorityText
			,COUNT(0) OVER () AS TotalCount
		FROM JobSearchPriorityMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND JobSearchPriorityText LIKE '%' + @SearchString + '%')
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'JobSearchPriorityID'
					AND @SortBy = 0
					THEN JobSearchPriorityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobSearchPriorityID'
					AND @SortBy = 1
					THEN JobSearchPriorityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'JobSearchPriorityText'
					AND @SortBy = 0
					THEN JobSearchPriorityText
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobSearchPriorityText'
					AND @SortBy = 1
					THEN JobSearchPriorityText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


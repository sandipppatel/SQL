

CREATE PROCEDURE [Beta_usp_GetAll_JobTitleMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.JobTitleMaster
	--Parameters	: Exec [Usp_GetAll_JobTitleMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(200) = NULL
	,@OrderBy VARCHAR(50) = 'JobTitleText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM JobTitleMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT JobTitleID
			,JobTitleText
			,COUNT(0) OVER () AS TotalCount
		FROM JobTitleMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND JobTitleText LIKE '%' + @SearchString + '%')
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'JobTitleID'
					AND @SortBy = 0
					THEN JobTitleID
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTitleID'
					AND @SortBy = 1
					THEN JobTitleID
				END DESC
			,CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 0
					THEN JobTitleText
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 1
					THEN JobTitleText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


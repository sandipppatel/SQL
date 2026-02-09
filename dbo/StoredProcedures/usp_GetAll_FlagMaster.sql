CREATE PROCEDURE [usp_GetAll_FlagMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Get All Record of dbo.FlagMaster
	--Parameters	: Exec [Usp_GetAll_FlagMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FlagName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM FlagMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT FlagID
			,FlagName
			,COUNT(0) OVER () AS TotalCount
		FROM FlagMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FlagName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				AND FlagID NOT IN (20 ,22)------ Exclude it, flage ID 20 is used for RTN App
		ORDER BY CASE 
				WHEN @OrderBy = 'FlagID'
					AND @SortBy = 0
					THEN FlagID
				END ASC
			,CASE 
				WHEN @OrderBy = 'FlagID'
					AND @SortBy = 1
					THEN FlagID
				END DESC
			,CASE 
				WHEN @OrderBy = 'FlagName'
					AND @SortBy = 0
					THEN FlagName
				END ASC
			,CASE 
				WHEN @OrderBy = 'FlagName'
					AND @SortBy = 1
					THEN FlagName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


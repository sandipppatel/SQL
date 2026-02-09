

CREATE PROCEDURE [Beta_usp_GetAll_SkillLevelMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.SkillLevelMaster
	--Parameters	: Exec [Usp_GetAll_SkillLevelMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SkillLevelName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SkillLevelMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SkillLevelID
			,SkillLevelName
			,COUNT(0) OVER () AS TotalCount
		FROM SkillLevelMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SkillLevelName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillLevelID'
					AND @SortBy = 0
					THEN SkillLevelID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillLevelID'
					AND @SortBy = 1
					THEN SkillLevelID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SkillLevelName'
					AND @SortBy = 0
					THEN SkillLevelName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillLevelName'
					AND @SortBy = 1
					THEN SkillLevelName

				END DESC
			,CASE 
				WHEN @OrderBy = 'OrderID'
					AND @SortBy = 0
					THEN OrderID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OrderID'
					AND @SortBy = 1
					THEN OrderID

				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


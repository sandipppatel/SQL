
CREATE PROCEDURE [Beta_Usp_Career_GetAll_SkillLevelMaster]
	-- =============================================
	-- Author		: Apeksha Patel
	-- Create date	: 20-March-2019
	-- Description	: Get All Record of dbo.SkillLevelMaster
	--Parameters	: Exec [Beta_Usp_Career_GetAll_SkillLevelMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SkillLevelID'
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
		WHERE (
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
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillLevelID'
					AND @SortBy = 0
					THEN Orderid
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillLevelID'
					AND @SortBy = 1
					THEN Orderid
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
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


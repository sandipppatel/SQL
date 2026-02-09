

CREATE PROCEDURE [Beta_usp_GetAll_SkillGroupMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.SkillGroupMaster
	--Parameters	: Exec [Usp_GetAll_SkillGroupMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SkillGroupName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SkillGroupMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SkillGroupID
			,SkillGroupName
			,COUNT(0) OVER () AS TotalCount
		FROM SkillGroupMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SkillGroupName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillGroupID'
					AND @SortBy = 0
					THEN SkillGroupID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillGroupID'
					AND @SortBy = 1
					THEN SkillGroupID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SkillGroupName'
					AND @SortBy = 0
					THEN SkillGroupName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillGroupName'
					AND @SortBy = 1
					THEN SkillGroupName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


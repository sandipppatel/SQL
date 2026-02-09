

CREATE PROCEDURE [Beta_usp_GetAll_SkillTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.SkillTypeMaster
	--Parameters	: Exec [Usp_GetAll_SkillTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SkillTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SkillTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SkillTypeID
			,SkillTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM SkillTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SkillTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillTypeID'
					AND @SortBy = 0
					THEN SkillTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillTypeID'
					AND @SortBy = 1
					THEN SkillTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'SkillTypeText'
					AND @SortBy = 0
					THEN SkillTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillTypeText'
					AND @SortBy = 1
					THEN SkillTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


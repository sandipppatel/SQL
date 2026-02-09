CREATE PROCEDURE [Beta_usp_GetAll_SkillSource]
	-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 13-09-2022
	-- Description	: Get All Record of dbo.SkillMaster
	--Parameters	: Exec [Beta_usp_GetAll_SkillSource] 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       12 Oct 2023         AI team Request       Changed SkillSource table link to AiDataLake Database 
-- =============================================

	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ProcessedSkill'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM SkillSource WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SkillSourceID
			,ProcessedSkill,Source
			,COUNT(0) OVER () AS TotalCount
		FROM [SkillSource] WITH (NOLOCK)
		WHERE (ProcessedSkill is not null and ProcessedSkill !='')
			  AND (ISDeleted <> 1 or ISDeleted is null or ISDeleted =0)
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ProcessedSkill LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillSourceID'
					AND @SortBy = 0
					THEN SkillSourceID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillSourceID'
					AND @SortBy = 1
					THEN SkillSourceID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ProcessedSkill'
					AND @SortBy = 0
					THEN ProcessedSkill
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProcessedSkill'
					AND @SortBy = 1
					THEN ProcessedSkill
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


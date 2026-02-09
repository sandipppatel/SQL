
CREATE PROCEDURE [Beta_usp_GetAll_FollowUpTypeMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/14/2019
-- Description	: Get All Record of dbo.FollowUpTypeMaster
--Parameters	: Exec [Beta_usp_GetAll_FollowUpTypeMaster]] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FollowUpTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM FollowUpTypeMaster where CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT FollowUpTypeID
			,FollowUpTypeText
			,FT.FollowUpStageID
			,FS.FollowUpStageText
			,COUNT(0) over() AS TotalCount
		FROM FollowUpTypeMaster FT WITH(NOLOCK)
			INNER JOIN FollowUpStageMaster FS WITH(NOLOCK) 
				ON FS.FollowUpStageID=FT.FollowUpStageID
		WHERE FT.CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FollowUpTypeText LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY FollowUpTypeText ASC 
		Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


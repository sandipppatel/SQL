
CREATE PROCEDURE [Beta_usp_GetAll_ReleaseNotes]
-- =============================================
-- Author		: Nehal T
-- Create date	: 06/23/2016
-- Description	: Get All Record of dbo.ReleaseNotes
--Parameters	: Exec [Usp_GetAll_ReleaseNotes] 
-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ReleaseDates'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ReleaseNotes
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ReleaseID
			,[Description] 
			,ReleaseDates
			,ReleaseType
			,COUNT(0) over() AS TotalCount
			,UM.UserID		
			,UM.DisplayUserName	
			,VersionNumber
		FROM ReleaseNotes RN WITH(NOLOCK)
			LEFT  join UserMAster UM WITH(NOLOCK)
				ON UM.UserID=RN.UserID		
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND [Description] LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'ReleaseDates'
					AND @SortBy = 0
					THEN ReleaseDates
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReleaseDates'
					AND @SortBy = 1
					THEN ReleaseDates
				END DESC
			,CASE 
				WHEN @OrderBy = 'ReleaseType'
					AND @SortBy = 0
					THEN ReleaseType
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReleaseType'
					AND @SortBy = 1
					THEN ReleaseType
				END DESC
			 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


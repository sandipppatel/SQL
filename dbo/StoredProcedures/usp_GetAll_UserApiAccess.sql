
CREATE PROCEDURE [usp_GetAll_UserApiAccess]
-- =============================================
-- Author		: Sandip Patel	
-- Create date	: 16-09-2016
-- Description	: Get All Record of dbo.UserApiAccess
--Parameters	: Exec [Usp_GetAll_UserApiAccess] 
-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'UserID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ActionMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT UserApiAccessID
				,UserID
				,ApiPortalID
				,IsAccess
			,COUNT(0) over() AS TotalCount
		FROM UserApiAccess
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND  UserID = @SearchString 
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 0
					THEN UserID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ApiPortalID'
					AND @SortBy = 1
					THEN ApiPortalID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ApiPortalID'
					AND @SortBy = 0
					THEN ApiPortalID
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserID'
					AND @SortBy = 1
					THEN UserID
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



CREATE PROCEDURE [usp_GetAll_RemoteUserLogin]
-- =============================================
-- Author		: Sandip Patel	
-- Create date	: 16-09-2016
-- Description	: Get All Record of dbo.RemoteUserLogin
--Parameters	: Exec [Usp_GetAll_RemoteUserLogin] 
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

		SELECT RemoteUserLoginID
				,UserID
				,StartDate
				,EndDate
			,COUNT(0) over() AS TotalCount
		FROM RemoteUserLogin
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
				WHEN @OrderBy = 'RemoteUserLoginID'
					AND @SortBy = 1
					THEN RemoteUserLoginID
				END DESC
			,CASE 
				WHEN @OrderBy = 'RemoteUserLoginID'
					AND @SortBy = 0
					THEN RemoteUserLoginID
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


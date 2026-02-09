CREATE PROCEDURE [usp_GetAll_ReleaseNotesCompleted]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 09/27/2017
-- Description	: Get All Record of dbo.ReleaseNotes Type Completed
--Parameters	: Exec [Usp_GetAll_ReleaseNotesCompleted] 
-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0	
	,@OrderBy VARCHAR(50) = 'ReleaseDates'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@StartDate DATETIME = NULL --N'2017-05-15'
	,@EndDate DATETIME = NULL  --N'2017-05-31'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ReleaseNotes
		END

		 IF @StartDate IS NULL OR @StartDate = ''
			 BEGIN
				SET @StartDate = CAST('1900-01-01 00:00:00' AS DATETIME)
				SET @EndDate = CAST('9999-12-31 23:59:59' AS DATETIME)
			 END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ReleaseID
			,[Description] 
			,ReleaseDates
			,ReleaseType
			,COUNT(0) over() AS TotalCount
		FROM ReleaseNotes
		WHERE ReleaseType in (1,2,4)
				AND  CAST(ReleaseDates AS DATE) between  CAST(@StartDate as DATE) and   CAST(@EndDate AS DATE) 
				
					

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

			 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


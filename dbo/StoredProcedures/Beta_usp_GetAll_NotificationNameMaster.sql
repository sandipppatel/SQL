CREATE PROCEDURE [Beta_usp_GetAll_NotificationNameMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 18-09-2018
-- Description	: Get All Record of dbo.NotificationNameMaster
-- =============================================
	@CompanyID TINYINT = 1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'NotificationName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM NotificationNameMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT NotificationID,
			NotificationName,
			NotificationSettingID,
			COUNT(0) over() AS TotalCount
		FROM NotificationNameMaster
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND NotificationName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'NotificationID'
					AND @SortBy = 0
					THEN NotificationID
				END ASC
			,CASE 
				WHEN @OrderBy = 'NotificationID'
					AND @SortBy = 1
					THEN NotificationID
				END DESC
			,CASE 
				WHEN @OrderBy = 'NotificationName'
					AND @SortBy = 0
					THEN NotificationName
				END ASC
			,CASE 
				WHEN @OrderBy = 'NotificationName'
					AND @SortBy = 1
					THEN NotificationName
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


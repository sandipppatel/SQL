


CREATE PROCEDURE [Beta_usp_GetAll_LeaveTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.LeaveTypeMaster
	-- Parameters	: Exec [Usp_GetAll_LeaveTypeMaster] 1,0,'Per', 'LeaveTypeText',0
	-- Select * from LeaveTypeMaster
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'LeaveTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM LeaveTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT LeaveTypeID
			,LeaveTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM LeaveTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND LeaveTypeText LIKE '%' + @SearchString + '%')
	
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'LeaveTypeID'
					AND @SortBy = 0
					THEN LeaveTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'LeaveTypeID'
					AND @SortBy = 1
					THEN LeaveTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'LeaveTypeText'
					AND @SortBy = 0
					THEN LeaveTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'LeaveTypeText'
					AND @SortBy = 1
					THEN LeaveTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


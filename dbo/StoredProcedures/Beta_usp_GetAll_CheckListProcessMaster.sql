
CREATE PROCEDURE [Beta_usp_GetAll_CheckListProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-02-2019	
	-- Description	: Get All Record of dbo.CheckListProcessMaster
	--Parameters	: 
	/*Exec [Beta_usp_GetAll_CheckListProcessMaster] 
				 @CompanyID=1,
					 @PageNo=1,
					 @PageSize=20,
					 @SearchString=NULL,
					 @OrderBy='DisplayOrder',
					 @SortBy=0					 

	 */
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DisplayOrder'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CheckListProcessMaster WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ProcessID
			,ProcessName as ProccessName
			,DisplayOrder
			,ProcessViewFile as ViewFile
			,COUNT(0) over() AS TotalCount
		FROM CheckListProcessMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ProcessName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ProcessName'
					AND @SortBy = 0
					THEN ProcessName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProcessName'
					AND @SortBy = 1
					THEN ProcessName
				END DESC
			,CASE 
				WHEN @OrderBy = 'ProcessID'
					AND @SortBy = 0
					THEN ProcessID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ProcessID'
					AND @SortBy = 1
					THEN ProcessID
					
				END DESC 
			,CASE 
				WHEN @OrderBy = 'DisplayOrder'
					AND @SortBy = 0
					THEN ProcessID
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisplayOrder'
					AND @SortBy = 1
					THEN ProcessID
					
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


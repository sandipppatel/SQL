
CREATE PROCEDURE [Beta_usp_GetAll_CheckListSubProcessMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 26-02-2019	
	-- Description	: Get All Record of dbo.CheckListProcessMaster
	--Parameters	: 
	/*Exec [Beta_usp_GetAll_CheckListSubProcessMaster] 
				 @CompanyID=1,
					 @PageNo=1,
					 @PageSize=20,
					 @SearchString=NULL,
					 @OrderBy='SubProcessName',
					 @SortBy=0					 

	 */
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'SubProcessName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CheckListSubProcessMaster WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
		CSPM1.SubProcessID
		,CSPM1.SubProcessName as SubProccessName
		,CSPM1.IsNotes
		,CSPM1.IsAttachment
		,CSPM1.IsEmail
		,CSPM1.IsReceivedYN
		,CSPM.SubProcessName as HeadSubProccessName
		,cp.ProcessName as ProccessName
		,cp.ProcessID
		,COUNT(0) over() AS TotalCount
		FROM CheckListSubProcessMaster CSPM
		RIGHT JOIN CheckListSubProcessMaster CSPM1
		ON CSPM.SubProcessID=CSPM1.HeadSubProcessID
		LEFT JOIN CheckListProcessMaster cp WITH(NOLOCK)
		ON CSPM1.ProcessID=cp.ProcessID
		WHERE cp.CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CSPM1.SubProcessName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SubProcessName'
					AND @SortBy = 0
					THEN CSPM1.SubProcessName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SubProcessName'
					AND @SortBy = 1
					THEN CSPM1.SubProcessName
				END DESC
			,CASE 
				WHEN @OrderBy = 'SubProcessID'
					AND @SortBy = 0
					THEN CSPM1.SubProcessID
				END ASC
			,CASE 
				WHEN @OrderBy = 'SubProcessID'
					AND @SortBy = 1
					THEN CSPM1.SubProcessID
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


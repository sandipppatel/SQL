
CREATE PROCEDURE [Beta_usp_GetAll_CheckMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017		
	-- Description	: Get All Record of dbo.CheckMaster
	--Parameters	: Exec [usp_GetAll_CheckMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Checks'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CheckMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CheckID
			,Checks
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,COUNT(0) over() AS TotalCount
		FROM CheckMaster
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Checks LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'CheckID'
					AND @SortBy = 0
					THEN CheckID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CheckID'
					AND @SortBy = 1
					THEN CheckID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Checks'
					AND @SortBy = 0
					THEN Checks
				END ASC
			,CASE 
				WHEN @OrderBy = 'Checks'
					AND @SortBy = 1
					THEN Checks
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



CREATE PROCEDURE [Beta_usp_GetAll_ActionMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06-09-2017
-- Description	: Get All Record of dbo.ActionMaster
--Parameters	: Exec [Usp_GetAll_ActionMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ActionName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ActionMaster where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ActionID
			,ActionName
			,ActionDescription
			,DisplayOrder
			,COUNT(0) over() AS TotalCount
		FROM ActionMaster
		WHERE CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ActionName LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ActionID'
					AND @SortBy = 0
					THEN ActionID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ActionID'
					AND @SortBy = 1
					THEN ActionID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 0
					THEN ActionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 1
					THEN ActionName
				END DESC
			,CASE 
				WHEN @OrderBy = 'ActionDescription'
					AND @SortBy = 0
					THEN ActionDescription
				END ASC
			,CASE 
				WHEN @OrderBy = 'ActionDescription'
					AND @SortBy = 1
					THEN ActionDescription
				END DESC
			,CASE 
				WHEN @OrderBy = 'DisplayOrder'
					AND @SortBy = 0
					THEN DisplayOrder
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisplayOrder'
					AND @SortBy = 1
					THEN DisplayOrder
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


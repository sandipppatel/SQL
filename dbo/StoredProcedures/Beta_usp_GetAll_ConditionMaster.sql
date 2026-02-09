

CREATE PROCEDURE [Beta_usp_GetAll_ConditionMaster]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-09-2017
-- Description	: Get All Record of dbo.ConditionMaster
--Parameters	: Exec [Usp_GetAll_ConditionMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ConditionID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ConditionMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ConditionID
			,ConditionText
			,COUNT(0) over() AS TotalCount
		FROM ConditionMaster  WITH (NOLOCK) 
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ConditionText LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ConditionID'
					AND @SortBy = 0
					THEN ConditionID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ConditionID'
					AND @SortBy = 1
					THEN ConditionID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ConditionText'
					AND @SortBy = 0
					THEN ConditionText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ConditionText'
					AND @SortBy = 1
					THEN ConditionText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


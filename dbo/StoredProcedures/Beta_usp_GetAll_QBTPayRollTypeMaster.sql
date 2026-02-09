
CREATE PROCEDURE [Beta_usp_GetAll_QBTPayRollTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.QBTPayRollTypeMaster
	--Parameters	: Exec [beta_Usp_GetAll_QBTPayRollTypeMaster] 
-- =============================================
	@CompanyID TINYINT=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'QBTPayRollTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM QBTPayRollTypeMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT QBTPayRollTypeID
			, QBTPayRollTypeText
			,COUNT(0) over() AS TotalCount
		FROM QBTPayRollTypeMaster
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND QBTPayRollTypeText LIKE '%' + @SearchString + '%'
				--AND QBTPayRollTypeID NOT IN (1,2,3,4,5,6,7)
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				--AND (1 = 1) AND QBTPayRollTypeID NOT IN (1,2,3,4,5,6,7)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'QBTPayRollTypeID'
					AND @SortBy = 0
					THEN QBTPayRollTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'QBTPayRollTypeID'
					AND @SortBy = 1
					THEN QBTPayRollTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'QBTPayRollTypeText'
					AND @SortBy = 0
					THEN QBTPayRollTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'QBTPayRollTypeText'
					AND @SortBy = 1
					THEN QBTPayRollTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


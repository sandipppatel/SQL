

CREATE PROCEDURE [Beta_usp_GetAll_IncentiveTypeMaster]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09-09-2019
-- Description	: Get All Record of dbo.IncentiveTypeMaster
--Parameters	: Exec [Beta_usp_GetAll_IncentiveTypeMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'IncentiveTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM IncentiveTypeMaster WHERE CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT IncentiveTypeID
			,IncentiveTypeText
			,COUNT(0) over() AS TotalCount
		FROM IncentiveTypeMaster WITH (NOLOCK) 
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND IncentiveTypeText LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'IncentiveTypeID'
					AND @SortBy = 0
					THEN IncentiveTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveTypeID'
					AND @SortBy = 1
					THEN IncentiveTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveTypeText'
					AND @SortBy = 0
					THEN IncentiveTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveTypeText'
					AND @SortBy = 1
					THEN IncentiveTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


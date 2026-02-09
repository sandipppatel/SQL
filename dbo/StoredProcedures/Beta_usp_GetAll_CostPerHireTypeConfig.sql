

CREATE PROCEDURE [Beta_usp_GetAll_CostPerHireTypeConfig]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 27-May-2020
-- Description	: Get All Record of dbo.Costperhiretype
--Parameters	: Exec [Beta_usp_GetAll_CostPerHireTypeConfig] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Text'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CostPerHireType where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CostPerHireTypeID
			,CostPerHireTypeText
			,CHT.CostTypeID
			,CTM.CostType AS CostTypeText
			,COUNT(0) over() AS TotalCount
		FROM CostPerHireType CHT WITH(NOLOCK) 
		Inner Join CostTypeMaster CTM WITH(NOLOCK) ON CTM.CostTypeID = CHT.CostTypeID
		WHERE CHT.CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CostPerHireTypeText LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 				
				WHEN @OrderBy = 'Text'
					AND @SortBy = 0
					THEN CostPerHireTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'Text'
					AND @SortBy = 1
					THEN CostPerHireTypeText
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


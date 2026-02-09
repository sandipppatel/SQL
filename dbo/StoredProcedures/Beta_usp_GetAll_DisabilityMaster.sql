CREATE PROCEDURE [Beta_usp_GetAll_DisabilityMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 18-05-2023
	-- Description	: Get All Record of dbo.DisabilityMaster
	--Parameters	: Exec [Beta_usp_GetAll_DisabilityMaster] 1, 10, 'American Indian', 'DisabilityText', 0
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'DisabilityText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM DisabilityMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT DisabilityID
			,DisabilityText
			,COUNT(0) OVER () AS TotalCount
		FROM DisabilityMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND DisabilityText LIKE '%' + @SearchString + '%'
	
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
		))
		ORDER BY CASE 
				WHEN @OrderBy = 'DisabilityID'
					AND @SortBy = 0
					THEN DisabilityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisabilityID'
					AND @SortBy = 1
					THEN DisabilityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'DisabilityText'
					AND @SortBy = 0
					THEN DisabilityText
				END ASC
			,CASE 
				WHEN @OrderBy = 'DisabilityText'
					AND @SortBy = 1
					THEN DisabilityText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


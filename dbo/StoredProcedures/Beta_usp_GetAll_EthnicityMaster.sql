CREATE PROCEDURE [Beta_usp_GetAll_EthnicityMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 18-05-2023
	-- Description	: Get All Record of dbo.EthnicityMaster
	--Parameters	: Exec [Beta_usp_GetAll_EthnicityMaster] 1, 10, 'American Indian', 'EthnicityText', 0
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'EthnicityText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EthnicityMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT EthnicityID
			,EthnicityText
			,COUNT(0) OVER () AS TotalCount
		FROM EthnicityMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND EthnicityText LIKE '%' + @SearchString + '%'
	
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
		))
		ORDER BY CASE 
				WHEN @OrderBy = 'EthnicityID'
					AND @SortBy = 0
					THEN EthnicityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'EthnicityID'
					AND @SortBy = 1
					THEN EthnicityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'EthnicityText'
					AND @SortBy = 0
					THEN EthnicityText
				END ASC
			,CASE 
				WHEN @OrderBy = 'EthnicityText'
					AND @SortBy = 1
					THEN EthnicityText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


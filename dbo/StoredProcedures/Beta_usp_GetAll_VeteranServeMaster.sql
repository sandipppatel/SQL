CREATE PROCEDURE [Beta_usp_GetAll_VeteranServeMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 18-05-2023
	-- Description	: Get All Record of dbo.VeteranServeMaster
	--Parameters	: Exec [Beta_usp_GetAll_VeteranServeMaster] 1, 10, 'American Indian', 'VeteranServeText', 0
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'VeteranServeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM VeteranServeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT VeteranServeID
			,VeteranServeText
			,COUNT(0) OVER () AS TotalCount
		FROM VeteranServeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND VeteranServeText LIKE '%' + @SearchString + '%'
	
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
		))
		ORDER BY CASE 
				WHEN @OrderBy = 'VeteranServeID'
					AND @SortBy = 0
					THEN VeteranServeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'VeteranServeID'
					AND @SortBy = 1
					THEN VeteranServeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'VeteranServeText'
					AND @SortBy = 0
					THEN VeteranServeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'VeteranServeText'
					AND @SortBy = 1
					THEN VeteranServeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


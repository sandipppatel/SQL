

CREATE PROCEDURE [Beta_usp_GetAll_VendorTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.VendorTypeMaster
	--Parameters	: Exec [Usp_GetAll_VendorTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(50) = NULL
	,@OrderBy VARCHAR(50) = 'VendorTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM VendorTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT VendorTypeID
			,VendorTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM VendorTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND VendorTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'VendorTypeID'
					AND @SortBy = 0
					THEN VendorTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'VendorTypeID'
					AND @SortBy = 1
					THEN VendorTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'VendorTypeText'
					AND @SortBy = 0
					THEN VendorTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'VendorTypeText'
					AND @SortBy = 1
					THEN VendorTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


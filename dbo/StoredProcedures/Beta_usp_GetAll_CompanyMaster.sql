

CREATE PROCEDURE [Beta_usp_GetAll_CompanyMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: Get All Record of dbo.CompanyMaster
	--Parameters	: Exec [Usp_GetAll_CompanyMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'CompanyCode'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CompanyMaster WITH (NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT cm.CompanyID
			  ,cm.CompanyCode
			  ,cm.CompanyName
			  ,cm.IsActive
			  ,cw.CompanyWebsiteID  
			  ,COUNT(0) OVER () AS TotalCount
		FROM CompanyMaster cm WITH (NOLOCK)
		left outer join CompanyWebsite cw WITH (NOLOCK) on cm.CompanyID=cw.CompanyID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND cm.CompanyName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 0
					THEN cm.CompanyID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyID'
					AND @SortBy = 1
					THEN cm.CompanyID
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyCode'
					AND @SortBy = 0
					THEN cm.CompanyCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyCode'
					AND @SortBy = 1
					THEN cm.CompanyCode
				END DESC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 0
					THEN cm.CompanyName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CompanyName'
					AND @SortBy = 1
					THEN cm.CompanyName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN cm.IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN cm.IsActive
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


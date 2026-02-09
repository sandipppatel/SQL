CREATE PROCEDURE [Beta_usp_GetAll_IndustryTypeMaster]
	-- =============================================
	-- Author		: Drashti patel
	-- Create date	: 20-11-2024
	-- Description	: Get All Record of dbo.IndustryTypeMaster
	-- Parameters	: Exec [Beta_usp_GetAll_IndustryTypeMaster] 1,1,20,null,'IndustryTypeName',0,1
	-- =============================================
	-- Parameters for IndustryTypeMaster Table
@CompanyID TINYINT=1
,@PageNo INT = 1
,@PageSize INT = 0
,@SearchString VARCHAR(100) = NULL
,@OrderBy VARCHAR(20) = 'IndustryTypeName'
,@SortBy BIT = 0 --Asc=0 ,desc=1
,@IsActive BIT = 1  
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.IndustryTypeMaster WITH (NOLOCK) 
				WHERE CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT IndustryTypeID
			,IndustryTypeName
			,IsActive
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.IndustryTypeMaster WITH (NOLOCK) 
		WHERE CompanyID=@CompanyID AND
		((@IsActive is not null and IsActive=@IsActive) OR (@IsActive is null and 1=1))  
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND IndustryTypeName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'IndustryTypeName'
					AND @SortBy = 0
					THEN IndustryTypeName
				END ASC
			,CASE 
				WHEN @OrderBy = 'IndustryTypeName'
					AND @SortBy = 1
					THEN IndustryTypeName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IndustryTypeID'
					AND @SortBy = 0
					THEN IndustryTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'IndustryTypeID'
					AND @SortBy = 1
					THEN IndustryTypeID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


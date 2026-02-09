


CREATE PROCEDURE [Beta_usp_GetAll_RegionMaster_ByCountry]
	-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 14-02-2023
	-- Description	: Get All Record of dbo.RegionMaster Countrywise
	-- Parameters	: Exec [Beta_usp_GetAll_RegionMaster_ByCountry] 
	/*Parameters will pass soon*/
	-- =============================================
	-- Parameters for RegionMaster Table
	 @CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@CountryID INT=0
	,@OrderBy VARCHAR(50) = 'RegionName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS

BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.RegionMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RegionID
			,RegionName
			,RM.CountryID			
			,CM.CountryName
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.RegionMaster RM WITH (NOLOCK)
		INNER JOIN CountryMaster CM WITH (NOLOCK)
			ON CM.CountryID=RM.CountryID
		WHERE RM.CompanyID=@CompanyID AND RM.CountryID=@CountryID
		--AND RM.CountryID=CASE WHEN @CountryID!=0 THEN @CountryID ELSE RM.CountryID END
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND RegionName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'RegionName'
					AND @SortBy = 0
					THEN RegionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RegionName'
					AND @SortBy = 1
					THEN RegionName
				END DESC
			,CASE 
				WHEN @OrderBy = 'RegionID'
					AND @SortBy = 0
					THEN RegionID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RegionID'
					AND @SortBy = 1
					THEN RegionID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


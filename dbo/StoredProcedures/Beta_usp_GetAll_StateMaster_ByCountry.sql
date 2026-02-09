CREATE PROCEDURE [Beta_usp_GetAll_StateMaster_ByCountry]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 14-02-2023
	-- Description	: Get All Record of dbo.StateMaster by Country
	-- Parameters	: Exec [Beta_usp_GetAll_StateMaster_ByCountry] 36,1,1,0,'','StateName',0
	-- =============================================
	-- Parameters for StateMaster table
	@CountryID int = null
	,@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(20) = 'StateName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.StateMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT SM.StateID
			,SM.StateName
			,SM.StateShortName
			,SM.CountryID
			,CM.CountryName
			,SM.RegionID
			,RM.RegionName
			,Count(1) OVER () AS TotalCount
		FROM dbo.StateMaster SM WITH (NOLOCK)
			INNER JOIN dbo.CountryMaster CM WITH (NOLOCK) ON SM.CountryID = CM.CountryID
			LEFT JOIN dbo.RegionMaster RM WITH (NOLOCK) ON SM.RegionID = RM.RegionID
		WHERE SM.CompanyID=@CompanyID AND SM.CountryID=@CountryID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND SM.StateName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 0
					THEN SM.StateName
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 1
					THEN SM.StateName
				END DESC
			,CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 0
					THEN CM.CountryName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CountryName'
					AND @SortBy = 1
					THEN CM.CountryName
				END DESC
			,CASE 
				WHEN @OrderBy = 'RegionName'
					AND @SortBy = 0
					THEN RM.RegionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RegionName'
					AND @SortBy = 1
					THEN RM.RegionName
				END DESC
				,CASE 
				WHEN @OrderBy = 'StateShortName'
					AND @SortBy = 0
					THEN SM.StateShortName
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateShortName'
					AND @SortBy = 1
					THEN SM.StateShortName
				END DESC
			,CASE 
				WHEN @OrderBy = 'StateID'
					AND @SortBy = 0
					THEN SM.StateID
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateID'
					AND @SortBy = 1
					THEN SM.StateID
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


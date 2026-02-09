CREATE PROCEDURE [Beta_usp_GetAll_StateMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.StateMaster
	-- Parameters	: Exec [usp_GetAll_StateMaster] 1,0,'test','StateName',0
	-- =============================================
	-- Parameters for StateMaster table
	--DECLARE
	@CompanyID tinyint=1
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
			INNER JOIN dbo.CountryMaster CM WITH (NOLOCK) 
			ON SM.CountryID = CM.CountryID
			LEFT JOIN dbo.RegionMaster RM WITH (NOLOCK) 
			ON SM.RegionID = RM.RegionID
		WHERE SM.CompanyID=@CompanyID 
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


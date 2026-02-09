


CREATE PROCEDURE [Beta_usp_GetAll_ZIPCodeMaster_ByCountry]
	-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 14-02-2023
	-- Description	: Get All Record of dbo.ZIPCodeMaster Countrywise
	--Parameters	: Exec [Usp_GetAll_ZIPCodeMaster_ByCountry] 
	-- =============================================
	@CountryID int=null
	,@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ZIPCode'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS


BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ZIPCodeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ZM.ZIPCodeID
			  ,ZM.ZIPCode
			  ,ZM.CityID
			  ,ZM.Latitude
			  ,ZM.Longitude
			  ,ZM.Timezone
			  ,ZM.DaylightSaving
			  ,cm.CityName
			  ,sm.StateName
			  ,CTM.CountryID
			  --,ctm.CountryShortName as  CountryName
			  ,ctm.CountryName as  CountryName
			,COUNT(0) OVER () AS TotalCount
		FROM ZIPCodeMaster ZM WITH (NOLOCK)
		INNER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID=ZM.CityID
		INNER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID=SM.StateID
		INNER JOIN CountryMaster CTM WITH (NOLOCK) ON CTM.CountryID=SM.CountryID
		WHERE zm.CompanyID=@CompanyID and CTM.CountryID=@CountryID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND(ZM.ZIPCode LIKE '%' + @SearchString + '%' 
					OR cm.CityName LIKE '%' + @SearchString + '%' 
					OR sm.StateName LIKE '%' + @SearchString + '%' 
					)
				)
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ZIPCodeID'
					AND @SortBy = 0
					THEN ZM.ZIPCodeID
				END ASC
			,
			CASE 
				WHEN @OrderBy = 'ZIPCodeID'
					AND @SortBy = 1
					THEN ZM.ZIPCodeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ZIPCode'
					AND @SortBy = 0
					THEN ZM.ZIPCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'ZIPCode'
					AND @SortBy = 1
					THEN ZM.ZIPCode
				END DESC
			,CASE 
				WHEN @OrderBy = 'CityName'
					AND @SortBy = 0
					THEN CM.CityName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CityName'
					AND @SortBy = 1
					THEN CM.CityName
				END DESC
				,CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 0
					THEN sm.StateName
				END ASC
			,CASE 
				WHEN @OrderBy = 'StateName'
					AND @SortBy = 1
					THEN SM.StateName
				END DESC
			,CASE 
				WHEN @OrderBy = 'Latitude'
					AND @SortBy = 0
					THEN Latitude
				END ASC
			,CASE 
				WHEN @OrderBy = 'Latitude'
					AND @SortBy = 1
					THEN Latitude
				END DESC
			,CASE 
				WHEN @OrderBy = 'Longitude'
					AND @SortBy = 0
					THEN Longitude
				END ASC
			,CASE 
				WHEN @OrderBy = 'Longitude'
					AND @SortBy = 1
					THEN Longitude
				END DESC
			,CASE 
				WHEN @OrderBy = 'Timezone'
					AND @SortBy = 0
					THEN Timezone
				END ASC
			,CASE 
				WHEN @OrderBy = 'Timezone'
					AND @SortBy = 1
					THEN Timezone
				END DESC
			,CASE 
				WHEN @OrderBy = 'DaylightSaving'
					AND @SortBy = 0
					THEN DaylightSaving
				END ASC
			,CASE 
				WHEN @OrderBy = 'DaylightSaving'
					AND @SortBy = 1
					THEN DaylightSaving
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


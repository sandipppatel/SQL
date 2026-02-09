
CREATE PROCEDURE [Beta_usp_Search_CityMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Get All Record of dbo.CityMaster
	-- Parameters	: Exec [usp_Search_CityMaster] 1, 100, 'Ensenada'
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = '""'
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@SearchString is null or @SearchString = '')
			BEGIN
				SET  @SearchString = '""'
			END 

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM CityMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		
		Select * from 
		(
		SELECT cm.CityID
			,cm.CityName 
			,sm.StateShortName 
		FROM CityMaster cm
		inner join StateMaster sm on sm.StateID=cm.StateID
		inner join CountryMaster ctm on sm.CountryID=ctm.CountryID
		inner join ZIPCodeMaster zm on zm.CityID=cm.CityID
		WHERE (
				(
					@SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND (
						Contains(CityName, @SearchString)
					)
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = '""'
					)
				AND (1 = 1)
				)
		Union

		
		SELECT cm.CityID
			,cm.CityName 
			,sm.StateShortName 
		FROM CityMaster cm
		inner join StateMaster sm on sm.StateID=cm.StateID
		inner join CountryMaster ctm on sm.CountryID=ctm.CountryID
		inner join ZIPCodeMaster zm on zm.CityID=cm.CityID
		WHERE (
				(
					@SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND (
						Contains(StateName, @SearchString)
					)
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = '""'
					)
				AND (1 = 1)
				)

		Union
		SELECT cm.CityID
			,cm.CityName 
			,sm.StateShortName 
		FROM CityMaster cm
		inner join StateMaster sm on sm.StateID=cm.StateID
		inner join CountryMaster ctm on sm.CountryID=ctm.CountryID
		inner join ZIPCodeMaster zm on zm.CityID=cm.CityID
		WHERE (
				(
					@SearchString <> '""'
					AND @SearchString IS NOT NULL
					)
				AND (
						Contains(ZIPCode, @SearchString)
					)
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = '""'
					)
				AND (1 = 1)
				)


		)as cmm

		ORDER BY cmm.CityID ASC
		OFFSET @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


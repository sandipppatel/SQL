

CREATE PROCEDURE [Beta_usp_GetAll_HumanRaceMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.HumanRaceMaster
	--Parameters	: Exec [Usp_GetAll_HumanRaceMaster] 1, 10, 'American Indian', 'HumanRaceText', 0
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'HumanRaceText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM HumanRaceMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT HumanRaceID
			,HumanRaceText
			,COUNT(0) OVER () AS TotalCount
		FROM HumanRaceMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND HumanRaceText LIKE '%' + @SearchString + '%'
	
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
		))
		ORDER BY CASE 
				WHEN @OrderBy = 'HumanRaceID'
					AND @SortBy = 0
					THEN HumanRaceID
				END ASC
			,CASE 
				WHEN @OrderBy = 'HumanRaceID'
					AND @SortBy = 1
					THEN HumanRaceID
				END DESC
			,CASE 
				WHEN @OrderBy = 'HumanRaceText'
					AND @SortBy = 0
					THEN HumanRaceText
				END ASC
			,CASE 
				WHEN @OrderBy = 'HumanRaceText'
					AND @SortBy = 1
					THEN HumanRaceText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


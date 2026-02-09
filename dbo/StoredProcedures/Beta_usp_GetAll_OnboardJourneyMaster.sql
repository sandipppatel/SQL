CREATE PROCEDURE [Beta_usp_GetAll_OnboardJourneyMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2020
	-- Description	: Get All Record of dbo.OnboardJourneyMaster
	-- =============================================
	@CompanyID INT=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'JourneyTitle'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM OnboardJourneyMaster WITH (NOLOCK) WHERE CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OnboardJourneyID
			,JourneyTitle
			,COUNT(0) OVER () AS TotalCount
		FROM OnboardJourneyMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND JourneyTitle LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OnboardJourneyID'
					AND @SortBy = 0
					THEN OnboardJourneyID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnboardJourneyID'
					AND @SortBy = 1
					THEN OnboardJourneyID
				END DESC
			,CASE 
				WHEN @OrderBy = 'JourneyTitle'
					AND @SortBy = 0
					THEN JourneyTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'JourneyTitle'
					AND @SortBy = 1
					THEN JourneyTitle
				END DESC
			 Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


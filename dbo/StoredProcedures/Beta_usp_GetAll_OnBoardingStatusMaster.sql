


CREATE PROCEDURE [Beta_usp_GetAll_OnBoardingStatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.OnBoardingStatusMaster
	--Parameters	: Exec [Usp_GetAll_OnBoardingStatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(50) = NULL
	,@OrderBy VARCHAR(50) = 'OnBoardingStatusText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM OnBoardingStatusMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OnBoardingStatusID
			,OnBoardingStatusText
			,COUNT(0) OVER () AS TotalCount
		FROM OnBoardingStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND OnBoardingStatusText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OnBoardingStatusID'
					AND @SortBy = 0
					THEN OnBoardingStatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnBoardingStatusID'
					AND @SortBy = 1
					THEN OnBoardingStatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'OnBoardingStatusText'
					AND @SortBy = 0
					THEN OnBoardingStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnBoardingStatusText'
					AND @SortBy = 1
					THEN OnBoardingStatusText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


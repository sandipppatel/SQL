
CREATE PROCEDURE [Beta_usp_GetAll_OnboardingCommonChecklistHeadingMaster]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 25 July 2022
-- Description	: Get All Record of dbo.OnboardingCommonChecklistHeadingMaster
--Parameters	: Exec [Beta_usp_GetAll_OnboardingCommonChecklistHeadingMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'OnboardingCommonChecklistHeadingName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM OnboardingCommonChecklistHeadingMaster where CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OnboardingCommonChecklistHeadingNameMasterID	
			,OnboardingCommonChecklistHeadingName	
			
			,COUNT(0) over() AS TotalCount
		FROM OnboardingCommonChecklistHeadingMaster
		WHERE CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND OnboardingCommonChecklistHeadingName LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OnboardingCommonChecklistHeadingNameMasterID'
					AND @SortBy = 0
					THEN OnboardingCommonChecklistHeadingNameMasterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnboardingCommonChecklistHeadingNameMasterID'
					AND @SortBy = 1
					THEN OnboardingCommonChecklistHeadingNameMasterID
				END DESC
			,CASE 
				WHEN @OrderBy = 'OnboardingCommonChecklistHeadingName'
					AND @SortBy = 0
					THEN OnboardingCommonChecklistHeadingName
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnboardingCommonChecklistHeadingName'
					AND @SortBy = 1
					THEN OnboardingCommonChecklistHeadingName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


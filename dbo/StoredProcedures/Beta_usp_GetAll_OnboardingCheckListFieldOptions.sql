CREATE PROCEDURE [Beta_usp_GetAll_OnboardingCheckListFieldOptions]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Get All Record of dbo.OnboardingCheckListFieldOptions
--Parameters	: Exec [Usp_GetAll_OnboardingCheckListFieldOptions] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'FieldOptionText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM OnboardingCheckListFieldOptions where CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OnboardingCheckListAddFieldOptionID
			,FieldOptionText
			,OCm.IsActive			
			,COUNT(0) over() AS TotalCount
		FROM OnboardingCheckListFieldOptions OCM WITH(NOLOCK)
		
		WHERE OCM.CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND FieldOptionText LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OnboardingCheckListAddFieldOptionID'
					AND @SortBy = 0
					THEN OnboardingCheckListAddFieldOptionID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnboardingCheckListAddFieldOptionID'
					AND @SortBy = 1
					THEN OnboardingCheckListAddFieldOptionID
				END DESC
			,CASE 
				WHEN @OrderBy = 'FieldOptionText'
					AND @SortBy = 0
					THEN FieldOptionText
				END ASC
			,CASE 
				WHEN @OrderBy = 'FieldOptionText'
					AND @SortBy = 1
					THEN FieldOptionText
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


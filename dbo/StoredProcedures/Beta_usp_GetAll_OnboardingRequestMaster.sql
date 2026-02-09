
CREATE PROCEDURE [Beta_usp_GetAll_OnboardingRequestMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Get All Record of dbo.OnboardingRequestMaster
--Parameters	: Exec [Usp_GetAll_OnboardingRequestMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Name'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM OnboardingRequestMaster where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT OnboardingRequestMasterID
			,OnboardingRequestMasterID
			,Name
			,Value
			,Text
			,SPName
			,CreatedBy
			,CreatedOn
			,ModifiedBy
			,ModifiedOn
			,IsActive
			,CompanyID
			,COUNT(0) over() AS TotalCount
		FROM OnboardingRequestMaster
		WHERE CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Name LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'OnboardingRequestMasterID'
					AND @SortBy = 0
					THEN OnboardingRequestMasterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'OnboardingRequestMasterID'
					AND @SortBy = 1
					THEN OnboardingRequestMasterID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Name'
					AND @SortBy = 0
					THEN Name
				END ASC
			,CASE 
				WHEN @OrderBy = 'Name'
					AND @SortBy = 1
					THEN Name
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


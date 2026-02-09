CREATE PROCEDURE [Beta_usp_GetAll_ControlValidationRuleMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/17/2021
-- Description	: Get All Record of dbo.ControlValidationRuleMaster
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
			FROM ControlValidationRuleMaster where CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ControlValidationRuleMasterID
			,Name
			,[Rule]
			,ErrorMessage
			,CompanyID		
			,COUNT(0) over() AS TotalCount
		FROM ControlValidationRuleMaster OCM WITH(NOLOCK)
		
		WHERE OCM.CompanyID=@CompanyID 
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
				WHEN @OrderBy = 'ControlValidationRuleMasterID'
					AND @SortBy = 0
					THEN ControlValidationRuleMasterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ControlValidationRuleMasterID'
					AND @SortBy = 1
					THEN ControlValidationRuleMasterID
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



CREATE PROCEDURE [Beta_usp_GetAll_RequestTypeControl]
-- =============================================
--Author		: Haresh Kyada
--Create date	: 06/17/2021
--Description	: Get All Record of dbo.RequestTypeControl
--Parameters	: Exec [Usp_GetAll_RequestTypeControl] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'Label'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM RequestTypeControl where CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RequestTypeControlID
			,OnboardingCheckListAddFieldOptionId
			,OnboardingCheckListID
			,Label
			,Type
			,IsRequired
			,DefaultValue
			,DataKey
			,IsActive
			,ControlValidationRuleID
			,CreatedBy
			,CreatedOn
			,UpdatedBy
			,UpdatedOn
			,Tooltip
			,MinLength
			,MaxLength				
			,CompanyID		
			,COUNT(0) over() AS TotalCount
		FROM RequestTypeControl OCM WITH(NOLOCK)
		
		WHERE OCM.CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND Label LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'RequestTypeControlID'
					AND @SortBy = 0
					THEN RequestTypeControlID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RequestTypeControlID'
					AND @SortBy = 1
					THEN RequestTypeControlID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Label'
					AND @SortBy = 0
					THEN Label
				END ASC
			,CASE 
				WHEN @OrderBy = 'Label'
					AND @SortBy = 1
					THEN Label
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



CREATE PROCEDURE [Beta_usp_GetAll_InterviewTemplateVariableMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 05/17/25021
-- Description	: Get All Record of InterviewTemplateVariableMaster
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'TemplateVariableText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@TemplateType INT=0
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM InterviewTemplateVariableMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT InterviewTemplateVariableID
			,TemplateVariableText
			,TemplateVariableValue
			,CompanyID
			,TemplateType
			,COUNT(0) over() AS TotalCount
		FROM InterviewTemplateVariableMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((@TemplateType>0 and TemplateType=@TemplateType)OR (@TemplateType=0 AND 1=1))
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND TemplateVariableText LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'InterviewTemplateVariableID'
					AND @SortBy = 0
					THEN InterviewTemplateVariableID
				END ASC
			,CASE 
				WHEN @OrderBy = 'InterviewTemplateVariableID'
					AND @SortBy = 1
					THEN InterviewTemplateVariableID
				END DESC
			,CASE 
				WHEN @OrderBy = 'TemplateVariableText'
					AND @SortBy = 0
					THEN TemplateVariableText
				END ASC
			,CASE 
				WHEN @OrderBy = 'TemplateVariableText'
					AND @SortBy = 1
					THEN TemplateVariableText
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


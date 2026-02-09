
CREATE PROCEDURE [Beta_usp_GetAll_ViewMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 19-08-2018
-- Description	: Get All Record of dbo.ViewMaster
--Parameters	: Exec [beta_Usp_GetAll_ViewMaster] 12,1,10,null,'ViewName',0,12
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ViewName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ViewMaster Where  CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ViewID
			,ViewName
			,ViewPath
			,ViewContent
			,ViewScope
			,CAT.ClientAccountName
			,TM.TemplateTypeText
			,tm.TemplateTypeID
			,cat.ClientAccountTypeID
			,COUNT(0) over() AS TotalCount
		FROM ViewMaster VM WITH(NOLOCK)
			INNER JOIN ClientAccountType CAT WITH(NOLOCK)
				ON CAT.ClientAccountTypeID=VM.ClientAccountTypeID
			LEFT JOIN TemplateTypeMaster TM WITH(NOLOCK)
				ON TM.TemplateTypeID=VM.TemplateTypeID
		WHERE VM.CompanyID=@CompanyID AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND (ViewName LIKE '%' + @SearchString + '%' OR ViewPath LIKE '%' + @SearchString + '%'))
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ViewID'
					AND @SortBy = 0
					THEN ViewID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ViewID'
					AND @SortBy = 1
					THEN ViewID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ViewName'
					AND @SortBy = 0
					THEN ViewName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ViewName'
					AND @SortBy = 1
					THEN ViewName
				END DESC
				,CASE 
				WHEN @OrderBy = 'ViewScope'
					AND @SortBy = 0
					THEN ViewScope
				END ASC
			,CASE 
				WHEN @OrderBy = 'ViewScope'
					AND @SortBy = 1
					THEN ViewScope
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


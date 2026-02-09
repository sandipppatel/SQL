


CREATE PROCEDURE [Beta_usp_GetAll_TemplateTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.TemplateTypeMaster
	-- Parameters	: Exec [usp_GetAll_TemplateTypeMaster] 1,0,'Email','TemplateTypeText',0
-- =============================================
 -- Parameters for TemplateTypeMaster table
	@CompanyID tinyint=1
	,@PageNo int = 1
	,@PageSize int = 0 
	,@SearchString varchar(100) = null
	,@OrderBy varchar(20) = 'TemplateTypeText'
	,@SortBy  BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM dbo.TemplateTypeMaster WITH (NOLOCK)
		END

	DECLARE @firstRecord INT
	SET @firstRecord = (@pageNo - 1) * @pageSize

 
  			SELECT 
  				TemplateTypeID, 
  				TemplateTypeText,
  				Count(1) Over() as TotalCount
  			FROM dbo.TemplateTypeMaster WITH(NOLOCK)
			WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND TemplateTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
				ORDER BY 
					CASE
						WHEN @OrderBy = 'TemplateTypeText' 
							AND @SortBy = 0 
							THEN TemplateTypeText
						END ASC
					,CASE 
						WHEN @OrderBy = 'TemplateTypeText' 
							AND @SortBy = 1 
							THEN TemplateTypeText
						END DESC
					,CASE 
						WHEN @OrderBy = 'TemplateTypeID' 
							AND @SortBy= 0  
							THEN TemplateTypeID
						END ASC
					,CASE 
						WHEN @OrderBy = 'TemplateTypeID' 
							AND @SortBy = 1 
							THEN TemplateTypeID
						END DESC
				OFFSET @firstRecord ROWS
				FETCH NEXT @pageSize ROWS ONLY
				OPTION (RECOMPILE);
	 
			
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


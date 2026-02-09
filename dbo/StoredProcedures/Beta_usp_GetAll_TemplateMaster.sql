

CREATE PROCEDURE [Beta_usp_GetAll_TemplateMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.TemplateMaster
	--Parameters	: Exec [Usp_GetAll_TemplateMaster] 1,20,'','',0,3,1
	-- Updated By   : Shailesh Desai For not show inactive template
	-- =============================================
	@CompanyID tinyint=0
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'TemplateTitle'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	,@TemplateTypeID INT=0
	,@IsActive BIT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM TemplateMaster WITH (NOLOCK) where CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT TM.TemplateID
			  ,TM.TemplateTitle
			  ,TM.IsTemplateActive
			  ,TM.TemplateTypeID
			  ,TtM.TemplateTypeText
			  ,TM.ClientAccountTypeID
			  ,CAT.ClientAccountName
			  ,COUNT(0) OVER () AS TotalCount
		FROM TemplateMaster TM WITH (NOLOCK)
		INNER JOIN TemplateTypeMaster ttm WITH (NOLOCK) 
			ON ttm.TemplateTypeID=tm.TemplateTypeID 
		INNER JOIN ClientAccountType CAT WITH (NOLOCK) 
			ON CAT.ClientAccountTypeID=TM.ClientAccountTypeID
		WHERE TM.CompanyID=@CompanyID 
		AND (
			((@TemplateTypeID<>0 and TM.TemplateTypeID=@TemplateTypeID) or (@TemplateTypeID=0 and 1=1))
			AND 
			((@IsActive <> 0 and TM.IsTemplateActive=1) or (@IsActive = 0 and 1=1))
				And
			 ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND TM.TemplateTitle LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
				)

		ORDER BY CASE 
				WHEN @OrderBy = 'TemplateID'
					AND @SortBy = 0
					THEN TM.TemplateID
				END ASC
			,CASE 
				WHEN @OrderBy = 'TemplateID'
					AND @SortBy = 1
					THEN TM.TemplateID
				END DESC
			,CASE 
				WHEN @OrderBy = 'TemplateTitle'
					AND @SortBy = 0
					THEN TM.TemplateTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'TemplateTitle'
					AND @SortBy = 1
					THEN TM.TemplateTitle
				END DESC
			,CASE 
				WHEN @OrderBy = 'TemplateFile'
					AND @SortBy = 0
					THEN TM.TemplateFile
				END ASC
			,CASE 
				WHEN @OrderBy = 'TemplateFile'
					AND @SortBy = 1
					THEN TM.TemplateFile
				END DESC
			,CASE 
				WHEN @OrderBy = 'IsTemplateActive'
					AND @SortBy = 0
					THEN TM.IsTemplateActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsTemplateActive'
					AND @SortBy = 1
					THEN TM.IsTemplateActive
				END DESC
			,CASE 
				WHEN @OrderBy = 'TemplateTypeID'
					AND @SortBy = 0
					THEN TM.TemplateTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'TemplateTypeID'
					AND @SortBy = 1
					THEN TM.TemplateTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientAccountTypeID'
					AND @SortBy = 0
					THEN TM.ClientAccountTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientAccountTypeID'
					AND @SortBy = 1
					THEN TM.ClientAccountTypeID
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


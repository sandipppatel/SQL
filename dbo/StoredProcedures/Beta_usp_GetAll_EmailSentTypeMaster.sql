

CREATE PROCEDURE [Beta_usp_GetAll_EmailSentTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.EmailSentTypeMaster
	--Parameters	: Exec [Usp_GetAll_EmailSentTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'EmailSentTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EmailSentTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT EmailSentTypeID
			,EmailSentTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM EmailSentTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND EmailSentTypeText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'EmailSentTypeID'
					AND @SortBy = 0
					THEN EmailSentTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmailSentTypeID'
					AND @SortBy = 1
					THEN EmailSentTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'EmailSentTypeText'
					AND @SortBy = 0
					THEN EmailSentTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmailSentTypeText'
					AND @SortBy = 1
					THEN EmailSentTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


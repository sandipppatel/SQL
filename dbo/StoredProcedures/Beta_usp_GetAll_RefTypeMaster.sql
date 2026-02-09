

CREATE PROCEDURE [Beta_usp_GetAll_RefTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.RefTypeMaster
	--Parameters	: Exec [Usp_GetAll_RefTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RefTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM RefTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RefTypeID
			,RefTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM RefTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND RefTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'RefTypeID'
					AND @SortBy = 0
					THEN RefTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RefTypeID'
					AND @SortBy = 1
					THEN RefTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'RefTypeText'
					AND @SortBy = 0
					THEN RefTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'RefTypeText'
					AND @SortBy = 1
					THEN RefTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


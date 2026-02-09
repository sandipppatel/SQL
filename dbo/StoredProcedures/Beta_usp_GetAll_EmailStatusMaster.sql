

CREATE PROCEDURE [Beta_usp_GetAll_EmailStatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.EmailStatusMaster
	--Parameters	: Exec [Usp_GetAll_EmailStatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'EmailStatusText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EmailStatusMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT EmailStatusID
			,EmailStatusText
			,COUNT(0) OVER () AS TotalCount
		FROM EmailStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND EmailStatusText LIKE '%' + @SearchString + '%'
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'EmailStatusID'
					AND @SortBy = 0
					THEN EmailStatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmailStatusID'
					AND @SortBy = 1
					THEN EmailStatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'EmailStatusText'
					AND @SortBy = 0
					THEN EmailStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmailStatusText'
					AND @SortBy = 1
					THEN EmailStatusText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_ClientMaturity]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017	
	-- Description	: Get All Record of dbo.ClientMaturity
	--Parameters	: Exec [Usp_GetAll_ClientMaturity] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'ClientMaturityID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientMaturity
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientMaturityID
			,MaturityText
			,MaturityValue
			,MaturityDescription
			,COUNT(0) OVER () AS TotalCount
		FROM ClientMaturity WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MaturityText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ClientMaturityID'
					AND @SortBy = 0
					THEN ClientMaturityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientMaturityID'
					AND @SortBy = 1
					THEN ClientMaturityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'MaturityText'
					AND @SortBy = 0
					THEN MaturityText
				END ASC
			,CASE 
				WHEN @OrderBy = 'MaturityText'
					AND @SortBy = 1
					THEN MaturityText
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


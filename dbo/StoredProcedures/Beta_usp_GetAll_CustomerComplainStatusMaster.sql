

CREATE PROCEDURE [Beta_usp_GetAll_CustomerComplainStatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.CustomerComplainStatusMaster
	--Parameters	: Exec [Usp_GetAll_CustomerComplainStatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(50) = NULL
	,@OrderBy VARCHAR(50) = 'CustomerComplainStatusText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM CustomerComplainStatusMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CustomerComplainStatusID
			,CustomerComplainStatusText
			,COUNT(0) OVER () AS TotalCount
		FROM CustomerComplainStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND CustomerComplainStatusText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'CustomerComplainStatusID'
					AND @SortBy = 0
					THEN CustomerComplainStatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'CustomerComplainStatusID'
					AND @SortBy = 1
					THEN CustomerComplainStatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'CustomerComplainStatusText'
					AND @SortBy = 0
					THEN CustomerComplainStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'CustomerComplainStatusText'
					AND @SortBy = 1
					THEN CustomerComplainStatusText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


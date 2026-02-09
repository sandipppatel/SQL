

CREATE PROCEDURE [Beta_usp_GetAll_HiringStatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.HiringStatusMaster
	--Parameters	: Exec [Usp_GetAll_HiringStatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'HiringStatusText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM HiringStatusMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT HiringStatusID
			,HiringStatusText
			,COUNT(0) OVER () AS TotalCount
		FROM HiringStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND HiringStatusText LIKE '%' + @SearchString + '%'
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'HiringStatusID'
					AND @SortBy = 0
					THEN HiringStatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'HiringStatusID'
					AND @SortBy = 1
					THEN HiringStatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'HiringStatusText'
					AND @SortBy = 0
					THEN HiringStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'HiringStatusText'
					AND @SortBy = 1
					THEN HiringStatusText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


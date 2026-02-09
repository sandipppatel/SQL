

CREATE PROCEDURE [Beta_usp_GetAll_GenderMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.GenderMaster
	--Parameters	: Exec [Usp_GetAll_GenderMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'GenderText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM GenderMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT GenderID
			,GenderText
			,COUNT(0) OVER () AS TotalCount
		FROM GenderMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND GenderText LIKE '%' + @SearchString + '%'
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'GenderID'
					AND @SortBy = 0
					THEN GenderID
				END ASC
			,CASE 
				WHEN @OrderBy = 'GenderID'
					AND @SortBy = 1
					THEN GenderID
				END DESC
			,CASE 
				WHEN @OrderBy = 'GenderText'
					AND @SortBy = 0
					THEN GenderText
				END ASC
			,CASE 
				WHEN @OrderBy = 'GenderText'
					AND @SortBy = 1
					THEN GenderText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_ReasonForNotHiredMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 128-2019
	-- Description	: Get All Record of ReasonForNotHiredMaster
	--Parameters	: Exec [Beta_usp_GetAll_ReasonForNotHiredMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ReasonForNotHiredText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ReasonForNotHiredMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ReasonForNotHiredID
			,ReasonForNotHiredText
			,COUNT(0) OVER () AS TotalCount
		FROM ReasonForNotHiredMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ReasonForNotHiredText LIKE '%' + @SearchString + '%'
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ReasonForNotHiredID'
					AND @SortBy = 0
					THEN ReasonForNotHiredID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForNotHiredID'
					AND @SortBy = 1
					THEN ReasonForNotHiredID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ReasonForNotHiredText'
					AND @SortBy = 0
					THEN ReasonForNotHiredText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForNotHiredText'
					AND @SortBy = 1
					THEN ReasonForNotHiredText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


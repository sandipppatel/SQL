
CREATE PROCEDURE [Beta_usp_GetAll_ReasonForDeclinationMaster]
	-- =============================================
-- Author		: Sweta Rana
-- Create date	: 16-08-2019
-- Description	: Get All Record of [dbo].[ReasonForDeclination]
--Parameters	: Exec [Beta_usp_GetAll_ReasonForDeclinationMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ReasonForDeclinationText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ReasonForDeclinationMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ReasonForDeclinationID
			,ReasonForDeclinationText
			,COUNT(0) over() AS TotalCount
		FROM ReasonForDeclinationMaster
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ReasonForDeclinationText LIKE '%' + @SearchString + '%'				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ReasonForDeclinationID'
					AND @SortBy = 0
					THEN ReasonForDeclinationID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForDeclinationID'
					AND @SortBy = 1
					THEN ReasonForDeclinationID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ReasonForDeclinationText'
					AND @SortBy = 0
					THEN ReasonForDeclinationText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForDeclinationText'
					AND @SortBy = 1
					THEN ReasonForDeclinationText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


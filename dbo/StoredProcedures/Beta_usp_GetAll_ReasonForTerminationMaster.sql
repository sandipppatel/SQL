


CREATE PROCEDURE [Beta_usp_GetAll_ReasonForTerminationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 128-2019
	-- Description	: Get All Record of ReasonForTerminationMaster
	--Parameters	: Exec [Beta_usp_GetAll_ReasonForTerminationMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ReasonForTerminationText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ReasonForTerminationMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ReasonForTerminationID
			,ReasonForTerminationText
			,COUNT(0) OVER () AS TotalCount
		FROM ReasonForTerminationMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ReasonForTerminationText LIKE '%' + @SearchString + '%'
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ReasonForTerminationID'
					AND @SortBy = 0
					THEN ReasonForTerminationID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForTerminationID'
					AND @SortBy = 1
					THEN ReasonForTerminationID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ReasonForTerminationText'
					AND @SortBy = 0
					THEN ReasonForTerminationText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ReasonForTerminationText'
					AND @SortBy = 1
					THEN ReasonForTerminationText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [Beta_usp_GetAll_InterviewResultMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.InterviewResultMaster
	--Parameters	: Exec [Usp_GetAll_InterviewResultMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'InterviewResultText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM InterviewResultMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT InterviewResultID
			,InterviewResultText
			,COUNT(0) OVER () AS TotalCount
		FROM InterviewResultMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND InterviewResultText LIKE '%' + @SearchString + '%')
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'InterviewResultID'
					AND @SortBy = 0
					THEN InterviewResultID
				END ASC
			,CASE 
				WHEN @OrderBy = 'InterviewResultID'
					AND @SortBy = 1
					THEN InterviewResultID
				END DESC
			,CASE 
				WHEN @OrderBy = 'InterviewResultText'
					AND @SortBy = 0
					THEN InterviewResultText
				END ASC
			,CASE 
				WHEN @OrderBy = 'InterviewResultText'
					AND @SortBy = 1
					THEN InterviewResultText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


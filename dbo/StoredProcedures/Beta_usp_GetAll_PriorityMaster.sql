

CREATE PROCEDURE [Beta_usp_GetAll_PriorityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.PriorityMaster
	--Parameters	: Exec [Beta_usp_GetAll_PriorityMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PriorityText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @assessQuestionPriority int =5;
		DECLARE @IsSelect BIT=1
		IF (@PageSize = 0)
			BEGIN
				SET @IsSelect=0
				SELECT @PageSize = Count(0)
				FROM PriorityMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT
		
			
		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PriorityID
			,PriorityText
			,COUNT(0) OVER () AS TotalCount
		FROM PriorityMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((@IsSelect=0 and PriorityID not in (@assessQuestionPriority)
			or @IsSelect=1 and 1=1))
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND PriorityText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'PriorityID'
					AND @SortBy = 0
					THEN PriorityID
				END ASC
			,CASE 
				WHEN @OrderBy = 'PriorityID'
					AND @SortBy = 1
					THEN PriorityID
				END DESC
			,CASE 
				WHEN @OrderBy = 'PriorityText'
					AND @SortBy = 0
					THEN PriorityText
				END ASC
			,CASE 
				WHEN @OrderBy = 'PriorityText'
					AND @SortBy = 1
					THEN PriorityText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


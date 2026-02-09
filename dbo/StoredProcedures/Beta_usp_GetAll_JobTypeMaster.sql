

CREATE PROCEDURE [Beta_usp_GetAll_JobTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.JobTypeMaster
	--Parameters	: Exec [Usp_GetAll_JobTypeMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'JobTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM JobTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT JobTypeID
			,JobTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM JobTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID  and IsActive = 1
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND JobTypeText LIKE '%' + @SearchString + '%')
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'JobTypeID'
					AND @SortBy = 0
					THEN JobTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTypeID'
					AND @SortBy = 1
					THEN JobTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'JobTypeText'
					AND @SortBy = 0
					THEN JobTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTypeText'
					AND @SortBy = 1
					THEN JobTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


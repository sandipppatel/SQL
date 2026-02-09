

CREATE PROCEDURE [Beta_usp_GetAll_MarriageStatusTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.MarriageStatusTypeMaster
	-- Parameters	: Exec [Usp_GetAll_MarriageStatusTypeMaster] 1,0,'In', 'MarriageStatusTypeText', 0
	-- Select * from MarriageStatusTypeMaster
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'MarriageStatusTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM MarriageStatusTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT MarriageStatusTypeID
			,MarriageStatusTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM MarriageStatusTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND MarriageStatusTypeText LIKE '%' + @SearchString + '%')
		
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'MarriageStatusTypeID'
					AND @SortBy = 0
					THEN MarriageStatusTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'MarriageStatusTypeID'
					AND @SortBy = 1
					THEN MarriageStatusTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'MarriageStatusTypeText'
					AND @SortBy = 0
					THEN MarriageStatusTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'MarriageStatusTypeText'
					AND @SortBy = 1
					THEN MarriageStatusTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO



CREATE PROCEDURE [Beta_Usp_Career_GetAll_PayRateTypeMaster]
	-- =============================================
	-- Author		: Apeksha Patel
	-- Create date	: 25-March-2019
	-- Description	: Get All Record of dbo.PayRateTypeMaster
	-- Parameters	: Exec [Beta_Usp_Career_GetAll_PayRateTypeMaster] 1,0,'M','PayRateTypeText',0
	-- Select * from PayRateTypeMaster
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PayRateTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM PayRateTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PayRateTypeID
			,PayRateTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM PayRateTypeMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND PayRateTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'PayRateTypeID'
					AND @SortBy = 0
					THEN PayRateTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'PayRateTypeID'
					AND @SortBy = 1
					THEN PayRateTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'PayRateTypeText'
					AND @SortBy = 0
					THEN PayRateTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'PayRateTypeText'
					AND @SortBy = 1
					THEN PayRateTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


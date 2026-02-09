

CREATE PROCEDURE [Beta_usp_GetAll_IntensityMaster]
	-- =============================================
	-- Author		: Nehal 
	-- Create date	: 18-01-2016
	-- Description	: Get All Record of dbo.IntensityMaster
	--Parameters	: Exec [usp_GetAll_IntensityMaster] 
	-- =============================================
	@CompanyID TINYINT=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(100) = N'IntensityLevel'
	,@SortBy BIT = 0 --desc=0 ,Asc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM [dbo].IntensityMaster WITH(NOLOCK)
				WHERE CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@PageNo - 1) * @PageSize

		SELECT im.IntensityMasterID
			,im.IntensityLevel
			,im.IntensityDescription
			,im.IntensityColor
			,im.IntensityTypeID
			,it.IntensityTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM dbo.IntensityMaster im WITH (NOLOCK)
		INNER JOIN IntensityType it WITH (NOLOCK) ON im.IntensityTypeID = it.IntensityTypeID
		WHERE IM.CompanyID=@CompanyID AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND im.IntensityLevel LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'IntensityLevel'
					AND @SortBy = 1
					THEN im.IntensityLevel
				END ASC
			,CASE 
				WHEN @OrderBy = 'IntensityLevel'
					AND @SortBy = 0
					THEN im.IntensityLevel
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


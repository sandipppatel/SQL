
CREATE PROCEDURE [Beta_usp_GetAll_PortalNameMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.PortalNameMaster
	--Parameters	: Exec [Usp_GetAll_PortalNameMaster] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'PortalNameText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM PortalNameMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT PortalNameID
			, PortalNameText
			,COUNT(0) over() AS TotalCount
		FROM PortalNameMaster
		WHERE CompanyID=@CompanyID 
		AND (	(
					(@SearchString <> '' AND @SearchString IS NOT NULL)
					AND PortalNameText LIKE '%' + @SearchString + '%'
				)
			OR (
					(
						@SearchString IS NULL OR @SearchString = ''
					) AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'PortalNameID'
					AND @SortBy = 0
					THEN PortalNameID
				END ASC
			,CASE 
				WHEN @OrderBy = 'PortalNameID'
					AND @SortBy = 1
					THEN PortalNameID
				END DESC
			,CASE 
				WHEN @OrderBy = 'PortalNameText'
					AND @SortBy = 0
					THEN PortalNameText
				END ASC
			,CASE 
				WHEN @OrderBy = 'PortalNameText'
					AND @SortBy = 1
					THEN PortalNameText
				END DESC
			Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO






CREATE PROCEDURE [Beta_usp_GetAll_VmsPortal]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 21-Aug-2020
-- Description	: Get All VMS Portal Master List
-- =============================================
 
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ClientPortalName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientPortalMaster
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientPortalID,ClientPortalName ,COUNT(0) over() AS TotalCount
		FROM ClientPortalMaster
		WHERE CompanyID=@CompanyID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ClientPortalName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
				ORDER BY CASE 
				WHEN @OrderBy = 'ClientPortalName'
					AND @SortBy = 0
					THEN ClientPortalName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientPortalName'
					AND @SortBy = 1
					THEN ClientPortalName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO


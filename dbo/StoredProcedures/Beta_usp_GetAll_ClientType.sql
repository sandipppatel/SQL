CREATE PROCEDURE [Beta_usp_GetAll_ClientType]
-- =============================================
-- Author		: Swetarana
-- Create date	: 11-3-2020
-- Description	: Get All Record of dbo.ClientTypeMaster
--Parameters	: Exec [Beta_usp_GetAll_ClientType] 
-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'ClientTypeID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientTypeMaster where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientTypeID
			 ,ClientType
			 ,COUNT(0) over() AS TotalCount
		FROM ClientTypeMaster
		WHERE CompanyID=@CompanyID 
		AND (
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ClientType LIKE '%' + @SearchString + '%')
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'ClientTypeID'
					AND @SortBy = 0
					THEN ClientTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientTypeID'
					AND @SortBy = 1
					THEN ClientTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientType'
					AND @SortBy = 0
					THEN ClientType
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientType'
					AND @SortBy = 1
					THEN ClientType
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


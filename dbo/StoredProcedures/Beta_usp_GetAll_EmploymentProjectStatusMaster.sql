

CREATE PROCEDURE [Beta_usp_GetAll_EmploymentProjectStatusMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: Get All Record of dbo.EmploymentProjectStatusMaster
	--Parameters	: Exec [Usp_GetAll_EmploymentProjectStatusMaster] 
	-- =============================================
	@CompanyID TINYINT=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'EmploymentProjectStatusText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM EmploymentProjectStatusMaster WITH (NOLOCK)
				WHERE CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT EmploymentProjectStatusMasterID
			,EmploymentProjectStatusText
			,COUNT(0) OVER () AS TotalCount
		FROM EmploymentProjectStatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND(
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND EmploymentProjectStatusText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'EmploymentProjectStatusMasterID'
					AND @SortBy = 0
					THEN EmploymentProjectStatusMasterID
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmploymentProjectStatusMasterID'
					AND @SortBy = 1
					THEN EmploymentProjectStatusMasterID
				END DESC
			,CASE 
				WHEN @OrderBy = 'EmploymentProjectStatusText'
					AND @SortBy = 0
					THEN EmploymentProjectStatusText
				END ASC
			,CASE 
				WHEN @OrderBy = 'EmploymentProjectStatusText'
					AND @SortBy = 1
					THEN EmploymentProjectStatusText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


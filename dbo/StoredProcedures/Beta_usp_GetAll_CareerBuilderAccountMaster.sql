CREATE PROCEDURE [Beta_usp_GetAll_CareerBuilderAccountMaster]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 07-09-2023	
	-- Description	: Get All Record of dbo.CareerBuilderAccountMaster
	-- Parameters	: Exec [Beta_usp_GetAll_CareerBuilderAccountMaster] 
	-- =============================================
	-- Parameters for CareerBuilderAccountMaster Table
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'UserEmail'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM dbo.CareerBuilderAccountMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT CareerBuilderAccountID
      ,UserEmail
      ,Password
      ,IsActive
      ,CreatedBy
      ,CreatedDate
      ,ModifiedBy
      ,ModifiedDate
  FROM dbo.CareerBuilderAccountMaster WITH(NOLOCK)
		WHERE 1=1 
		AND ( 
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND UserEmail LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'UserEmail'
					AND @SortBy = 0
					THEN UserEmail
				END ASC
			,CASE 
				WHEN @OrderBy = 'UserEmail'
					AND @SortBy = 1
					THEN UserEmail
				END DESC
				--Added by Kruti 
				 
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 0
					THEN IsActive
				END ASC
			,CASE 
				WHEN @OrderBy = 'IsActive'
					AND @SortBy = 1
					THEN IsActive
				END DESC OFFSET @firstRecord ROWS

		FETCH NEXT @pageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO


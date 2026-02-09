

CREATE PROCEDURE [Beta_usp_GetAll_StatusMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.StatusMaster
	--Parameters	: Exec [Usp_GetAll_StatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'StatusName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM StatusMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT StatusID
			,StatusName
			,StatusDescription
			,COUNT(0) OVER () AS TotalCount
		FROM StatusMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND ((
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND StatusName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'StatusID'
					AND @SortBy = 0
					THEN StatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'StatusID'
					AND @SortBy = 1
					THEN StatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'StatusName'
					AND @SortBy = 0
					THEN StatusName
				END ASC
			,CASE 
				WHEN @OrderBy = 'StatusName'
					AND @SortBy = 1
					THEN StatusName
				END DESC
			,CASE 
				WHEN @OrderBy = 'StatusDescription'
					AND @SortBy = 0
					THEN StatusDescription
				END ASC
			,CASE 
				WHEN @OrderBy = 'StatusDescription'
					AND @SortBy = 1
					THEN StatusDescription
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


CREATE PROCEDURE [Beta_usp_GetAll_ClientAccountType]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 18-01-2017
	-- Description	: Get All Record of dbo.ClientAccountType
	--Parameters	: Exec [Usp_GetAll_ClientAccountType] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'ClientAccountName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ClientAccountType
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ClientAccountTypeID
			,Perfix
			,ClientAccountName
			,cm.CompanyName
			,ct.CompanyID
			,COUNT(0) OVER () AS TotalCount
		FROM ClientAccountType ct WITH (NOLOCK)
			INNER JOIN CompanyMaster cm WITH (NOLOCK) on cm.CompanyID=ct.CompanyID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ClientAccountName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'ClientAccountTypeID'
					AND @SortBy = 0
					THEN ClientAccountTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientAccountTypeID'
					AND @SortBy = 1
					THEN ClientAccountTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'Perfix'
					AND @SortBy = 0
					THEN Perfix
				END ASC
			,CASE 
				WHEN @OrderBy = 'Perfix'
					AND @SortBy = 1
					THEN Perfix
				END DESC
			,CASE 
				WHEN @OrderBy = 'ClientAccountName'
					AND @SortBy = 0
					THEN ClientAccountName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientAccountName'
					AND @SortBy = 1
					THEN ClientAccountName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


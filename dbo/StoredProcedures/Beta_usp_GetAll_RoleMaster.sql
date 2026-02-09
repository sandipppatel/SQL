CREATE PROCEDURE [Beta_usp_GetAll_RoleMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 21-01-2016
	-- Description	: Get All Record of dbo.RoleMaster
	--Parameters	: Exec [Usp_GetAll_RoleMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RoleName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM RoleMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RoleID
			,RoleName
			,COUNT(0) OVER () AS TotalCount
			,CTM.CompanyUserType
		FROM RoleMaster RM WITH (NOLOCK)
		LEFT JOIN CompanyUserTypeMaster CTM WITH(NOLOCK)
			ON CTM.CompanyUserTypeID=RM.CompanyUserTypeID
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND RoleName LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 0
					THEN RoleID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleID'
					AND @SortBy = 1
					THEN RoleID
				END DESC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 0
					THEN RoleName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RoleName'
					AND @SortBy = 1
					THEN RoleName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


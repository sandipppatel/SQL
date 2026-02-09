CREATE PROCEDURE [usp_GetAll_ContractTypeMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: Get All Record of dbo.ContractTypeMaster
	--Parameters	: Exec [Usp_GetAll_ContractTypeMaster] 
	-- =============================================
	@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(50) = NULL
	,@OrderBy VARCHAR(50) = 'ContractTypeText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM ContractTypeMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT ContractTypeID
			,ContractTypeText
			,COUNT(0) OVER () AS TotalCount
		FROM ContractTypeMaster WITH (NOLOCK)
		WHERE (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND ContractTypeText LIKE '%' + @SearchString + '%'
				)
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				)
		ORDER BY CASE 
				WHEN @OrderBy = 'ContractTypeID'
					AND @SortBy = 0
					THEN ContractTypeID
				END ASC
			,CASE 
				WHEN @OrderBy = 'ContractTypeID'
					AND @SortBy = 1
					THEN ContractTypeID
				END DESC
			,CASE 
				WHEN @OrderBy = 'ContractTypeText'
					AND @SortBy = 0
					THEN ContractTypeText
				END ASC
			,CASE 
				WHEN @OrderBy = 'ContractTypeText'
					AND @SortBy = 1
					THEN ContractTypeText
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO





CREATE PROCEDURE [Beta_usp_GetAll_IncentiveMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.IncentiveMaster
	--Parameters	: Exec [Usp_GetAll_IncentiveMaster] 1, 10 , 'Qu', 'IncentiveTitle', 1
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'IncentiveTitle'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM IncentiveMaster WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT IncentiveID
			,IncentiveTitle
			,IncentiveDescription
			,COUNT(0) OVER () AS TotalCount
		FROM IncentiveMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND IncentiveTitle LIKE '%' + @SearchString + '%')
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'IncentiveID'
					AND @SortBy = 0
					THEN IncentiveID
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveID'
					AND @SortBy = 1
					THEN IncentiveID
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveTitle'
					AND @SortBy = 0
					THEN IncentiveTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveTitle'
					AND @SortBy = 1
					THEN IncentiveTitle
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveDescription'
					AND @SortBy = 0
					THEN IncentiveDescription
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveDescription'
					AND @SortBy = 1
					THEN IncentiveDescription
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


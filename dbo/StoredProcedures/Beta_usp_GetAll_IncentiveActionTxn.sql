

CREATE PROCEDURE [Beta_usp_GetAll_IncentiveActionTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get All Record of dbo.IncentiveActionTxn
	--Parameters	: Exec [Usp_GetAll_IncentiveActionTxn] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'IncentiveID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)
				FROM IncentiveActionTxn WITH (NOLOCK)
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT iat.IncentiveActionTxnID
			  ,iat.IncentiveID
			  ,iat.ActionID
			  ,iat.IncentiveAmount
			  ,am.ActionName
			  ,im.IncentiveTitle
			  ,im.IncentiveDescription
			  ,COUNT(0) OVER () AS TotalCount
		FROM IncentiveActionTxn iat WITH (NOLOCK)
		inner join IncentiveMaster im WITH (NOLOCK) on im.IncentiveID=iat.IncentiveID
		inner join ActionMaster am WITH (NOLOCK) on am.ActionID=iat.ActionID
		WHERE iat.CompanyID=@CompanyID 
		AND(
				((
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND iat.IncentiveID LIKE '%' + @SearchString + '%')
			
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'IncentiveActionTxnID'
					AND @SortBy = 0
					THEN iat.IncentiveActionTxnID
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveActionTxnID'
					AND @SortBy = 1
					THEN iat.IncentiveActionTxnID
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveTitle'
					AND @SortBy = 0
					THEN im.IncentiveTitle
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveTitle'
					AND @SortBy = 1
					THEN im.IncentiveTitle
				END DESC
			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 0
					THEN am.ActionName
				END ASC
			,CASE 
				WHEN @OrderBy = 'ActionName'
					AND @SortBy = 1
					THEN am.ActionName
				END DESC
			,CASE 
				WHEN @OrderBy = 'IncentiveAmount'
					AND @SortBy = 0
					THEN iat.IncentiveAmount
				END ASC
			,CASE 
				WHEN @OrderBy = 'IncentiveAmount'
					AND @SortBy = 1
					THEN iat.IncentiveAmount
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


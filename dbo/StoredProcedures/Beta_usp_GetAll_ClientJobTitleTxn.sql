

CREATE PROCEDURE [Beta_usp_GetAll_ClientJobTitleTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017	
	-- Description	: Get All talent pool job title for client	
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT=0
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'JobTitleText'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM  ClientJobTitleTxn WITH(NOLOCK) WHERE ClientID=@ClientID AND CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
		ClientJobTitleTxnID
		,cst.JobTitleID
		,ClientID
		,SM.JobTitleText
		,COUNT(0) OVER () AS TotalCount
		FROM ClientJobTitleTxn cst WITH (NOLOCK)
		inner join JobTitleMaster sm WITH(NOLOCK)
			ON SM.JobTitleID=cst.JobTitleID
		WHERE cst.CompanyID=@CompanyID
		AND CST.ClientID=@ClientID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND sm.JobTitleText LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 0
					THEN JobTitleText
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 1
					THEN JobTitleText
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


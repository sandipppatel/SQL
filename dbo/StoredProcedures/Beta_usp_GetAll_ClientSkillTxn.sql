

CREATE PROCEDURE [Beta_usp_GetAll_ClientSkillTxn]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017	
	-- Description	: Get All talent pool skill for client	
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT=0
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(500) = NULL
	,@OrderBy VARCHAR(50) = 'SkillName'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM  ClientSkillTxn WITH(NOLOCK) WHERE ClientID=@ClientID AND CompanyID=@CompanyID
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT 
		ClientSkillTxnID
		,cst.SkillID
		,ClientID
		,SM.SkillName
		,COUNT(0) OVER () AS TotalCount
		FROM ClientSkillTxn cst WITH (NOLOCK)
		inner join SkillMaster sm WITH(NOLOCK)
			ON SM.SkillID=cst.SkillID
		WHERE cst.CompanyID=@CompanyID
			AND cst.ClientID=@ClientID 
		AND (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND sm.SkillName LIKE '%' + @SearchString + '%'
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'SkillName'
					AND @SortBy = 0
					THEN SkillName
				END ASC
			,CASE 
				WHEN @OrderBy = 'SkillName'
					AND @SortBy = 1
					THEN SkillName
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


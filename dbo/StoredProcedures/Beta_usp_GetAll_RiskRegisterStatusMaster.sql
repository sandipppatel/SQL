
CREATE PROCEDURE [Beta_usp_GetAll_RiskRegisterStatusMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 17-12-2019
	-- Description	: Get All Record of dbo.RiskRegisterStatusMaster
	--Parameters	: Exec [Beta_usp_GetAll_RiskRegisterStatusMaster] 
	-- =============================================
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RiskRegisterStatusID'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM RiskRegisterStatusMaster WITH(NOLOCK)
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RiskRegisterStatusID as StatusID
			,RiskRegisterStatusName as StatusName
			,COUNT(0) over() AS TotalCount
		FROM RiskRegisterStatusMaster WITH(NOLOCK)
		WHERE 
		 (
				(
					@SearchString <> ''
					AND @SearchString IS NOT NULL
					)
				AND RiskRegisterStatusName LIKE '%' + @SearchString + '%' 
				
			OR (
				(
					@SearchString IS NULL
					OR @SearchString = ''
					)
				AND (1 = 1)
				))
		ORDER BY CASE 
				WHEN @OrderBy = 'RiskRegisterStatusID'
					AND @SortBy = 0
					THEN RiskRegisterStatusID
				END ASC
			,CASE 
				WHEN @OrderBy = 'RiskRegisterStatusID'
					AND @SortBy = 1
					THEN RiskRegisterStatusID
				END DESC
			,CASE 
				WHEN @OrderBy = 'RiskRegisterStatusName'
					AND @SortBy = 0
					THEN RiskRegisterStatusName
				END ASC
			,CASE 
				WHEN @OrderBy = 'RiskRegisterStatusName'
					AND @SortBy = 1
					THEN RiskRegisterStatusName
				END DESC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


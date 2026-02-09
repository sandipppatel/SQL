
CREATE PROCEDURE [Usp_SC_GetAll_TenantSectionTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- EXEC Usp_SC_GetAll_TenantSectionTxn 24
-- =============================================
@TenantMasterId AS INT = 0,
@PageNo INT = 1,
@PageSize INT = 100
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	--DECLARE @firstRecord INT;
	--SET @firstRecord = (@PageNo - 1) * @PageSize;

	SELECT  
	  TST.SortIndex
	  ,TST.TenantSectionTxnId
      ,TST.TenantMasterId
      ,TST.ClientMenuId
	  ,ISNULL(TST.TenantDataSectionMasterId,0)  AS TenantDataSectionMasterId
      ,TST.SectionName
      ,TST.SectionContent
      ,TST.InternalStyle    
	  ,TST.InternalScript 
	  ,TST.ExternalStyle 
	  ,TST.ExternalScript 
	  ,TST.IsDynamicDataLoad 
	  ,CM.Name AS MenuName
	  ,CM.Controller
	  ,CM.Action
	  ,COUNT(0) OVER () AS TotalCount
		FROM [dbo].[TenantSectionTxn] TST WITH(NOLOCK) 
		INNER JOIN TenantMaster TM WITH(NOLOCK) ON TST.TenantMasterId = TM.TenantMasterId
		INNER JOIN ClientMenu CM WITH(NOLOCK) ON CM.ClientMenuId = TST.ClientMenuId
		WHERE TST.TenantMasterId = @TenantMasterId
		ORDER BY TST.ClientMenuId, TST.SortIndex ASC
	--OFFSET @firstRecord ROWS FETCH NEXT @PageSize ROWS ONLY
	--OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


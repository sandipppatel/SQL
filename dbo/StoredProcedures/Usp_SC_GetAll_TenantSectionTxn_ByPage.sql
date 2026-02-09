
CREATE PROCEDURE [Usp_SC_GetAll_TenantSectionTxn_ByPage]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-10-2023
-- EXEC Usp_SC_GetAll_TenantSectionTxn_ByPage 22, 'Home', 'Index'
-- =============================================
@TenantMasterId AS INT = 0,
@Controller NVARCHAR(64) = NULL,
@Action NVARCHAR(64) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		SELECT
			TST.SortIndex
		   ,TST.TenantSectionTxnId
		   ,TST.TenantMasterId
		   ,TST.ClientMenuId
		   ,ISNULL(TST.TenantDataSectionMasterId, 0) AS TenantDataSectionMasterId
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
		FROM TenantSectionTxn TST WITH (NOLOCK)
		INNER JOIN ClientMenu CM WITH (NOLOCK)
			ON CM.ClientMenuId = TST.ClientMenuId
		WHERE TST.TenantMasterId = @TenantMasterId
		AND CM.IsActive = 1
		AND CM.Controller = @Controller
		AND CM.Action = @Action;

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO


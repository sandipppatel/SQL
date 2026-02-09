
CREATE PROCEDURE [Usp_SC_Get_TenantSectionTxn_Compare]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 29-02-2024
-- Description:	Tenant Section for Comparasion
-- EXEC Usp_SC_Get_TenantSectionTxn_Compare 713
-- =============================================
@TenantSectionTxnId AS INT = NULL
AS
BEGIN
	SELECT TOP 1
		[TenantSectionTxnId]
	   ,[TenantMasterId]
	   ,[ClientMenuId]
	   ,[TenantDataSectionMasterId]
	   ,[SectionName]
	   ,[SectionContent]
	   ,[InternalStyle]
	   ,[InternalScript]
	   ,[ExternalStyle]
	   ,[ExternalScript]
	   ,[IsDynamicDataLoad]
	   ,[SortIndex]
	FROM TenantSectionTxn TST WITH (NOLOCK)
	WHERE TST.TenantSectionTxnId = @TenantSectionTxnId;

	SELECT TOP 1
		[TenantSectionTxnId]
	   ,[TenantMasterId]
	   ,[ClientMenuId]
	   ,[TenantDataSectionMasterId]
	   ,[SectionName]
	   ,[SectionContent]
	   ,[InternalStyle]
	   ,[InternalScript]
	   ,[ExternalStyle]
	   ,[ExternalScript]
	   ,[IsDynamicDataLoad]
	   ,[SortIndex]
	FROM TenantSectionHistoryTxn TST WITH (NOLOCK)
	WHERE TST.TenantSectionTxnId = @TenantSectionTxnId
	ORDER BY TenantSectionHistoryTxnId DESC;
END

GO


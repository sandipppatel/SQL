

CREATE PROCEDURE [Usp_SC_CaseManagement_GetMasterListEntryTypeList]
AS
BEGIN
	SET NOCOUNT ON;
	SELECT * FROM [CaseManagementMasterListEntryType] ORDER BY Name
END

GO




CREATE FUNCTION [dbo].[UDF_SC_CaseManagement_GetMasterValue] 
(
	@ID INT
)
RETURNS NVARCHAR(100)
AS
BEGIN
	DECLARE @VALUE NVARCHAR(100)
	SELECT @VALUE = [Value] From CaseManagementMasterList WHERE CaseManagementMasterList.MasterListID = @ID
	RETURN ISNULL(@VALUE, '')
END

GO


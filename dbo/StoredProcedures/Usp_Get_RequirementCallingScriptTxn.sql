CREATE PROCEDURE [Usp_Get_RequirementCallingScriptTxn]
    @RequirementId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT RequirementCallingScriptTxnID, RequirementId, CompanyId, CallingScriptText, 
           CreatedDate, CreatedBy, ModifiedDate, ModifiedBy, IsActive
    FROM dbo.RequirementCallingScriptTxn
    WHERE RequirementId = @RequirementId;
END;

GO


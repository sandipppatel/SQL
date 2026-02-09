  
-- =============================================  
-- Author        : Final Patel  
-- Create date   : 2025-04-09  
-- Description   : Retrieve Requirement Calling Script Transaction by RequirementId  
-- Parameters    : EXEC [dbo].[Beta_usp_Get_RequirementCallingScriptTxn]   
--                   @RequirementId = 1  
-- =============================================  
  
CREATE PROCEDURE [dbo].[Beta_usp_Get_RequirementCallingScriptTxn]  
    @RequirementId INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT RequirementCallingScriptTxnID, RequirementId, CompanyId, CallingScriptText,   
           CreatedDate, CreatedBy, ModifiedDate, ModifiedBy, IsActive  
    FROM dbo.RequirementCallingScriptTxn WITH (NOLOCK)  
    WHERE RequirementId = @RequirementId;  
END;

GO


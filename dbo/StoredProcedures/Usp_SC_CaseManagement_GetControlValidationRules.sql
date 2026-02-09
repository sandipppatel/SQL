CREATE PROCEDURE [Usp_SC_CaseManagement_GetControlValidationRules]
-- ================================================================================================          
-- Author  : Haresh Kyada          
-- Created on :       
-- Description : Get Control Validation Rules          
-- Parameters : EXEC [Usp_SC_CaseManagement_GetControlValidationRules]          
-- =================================================================================================
AS  
BEGIN    
	BEGIN TRY    
	SET NOCOUNT ON;  
		SELECT   
		ControlValidationRuleID, Name, [Rule]  
		FROM [CaseManagementControlValidationRule]  
		ORDER BY [NAME]  
	END TRY  
	BEGIN CATCH  
		EXEC uspErrorHandling  
	END CATCH  
END

GO





CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlList] (@ClientID INT, @RequestTypeTitleID int = NULL)
AS
BEGIN

	BEGIN TRY

		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;
		SELECT 
				CaseManagementRequestType.Name AS RequestTypeName,
				CaseManagementRequestTypeTitle.Name AS [CaseManagementRequestTypeTitle],
				CaseManagementControlValidationRule.Name As ValidationRuleName,
				CaseManagementControlValidationRule.[Rule] As ValidationRuleFormula,
				CaseManagementRequestTypeControl.*
			FROM CaseManagementRequestType
			INNER JOIN CaseManagementRequestTypeTitle ON CaseManagementRequestType.RequestTypeID = CaseManagementRequestTypeTitle.RequestTypeID
			INNER JOIN CaseManagementRequestTypeControl ON CaseManagementRequestTypeTitle.RequestTypeTitleID = CaseManagementRequestTypeControl.RequestTypeTitleID
			LEFT JOIN CaseManagementControlValidationRule ON CaseManagementControlValidationRule.ControlValidationRuleID = CaseManagementRequestTypeControl.ControlValidationRuleID
			WHERE CaseManagementRequestType.ClientID = @ClientID AND (@RequestTypeTitleID IS NULL OR CaseManagementRequestTypeTitle.RequestTypeTitleID = @RequestTypeTitleID)
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling
	END CATCH
END

GO


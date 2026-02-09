

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlListByRequestType] (@RequestTypeID int)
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
				CaseManagementRequestTypeTitle.*
			FROM CaseManagementRequestType WITH(NOLOCK)
			INNER JOIN CaseManagementRequestTypeTitle WITH(NOLOCK) ON CaseManagementRequestType.RequestTypeID = CaseManagementRequestTypeTitle.RequestTypeID
			INNER JOIN CaseManagementRequestTypeControl WITH(NOLOCK) ON CaseManagementRequestTypeTitle.RequestTypeTitleID = CaseManagementRequestTypeControl.RequestTypeTitleID
			LEFT JOIN CaseManagementControlValidationRule WITH(NOLOCK) ON CaseManagementControlValidationRule.ControlValidationRuleID = CaseManagementRequestTypeControl.ControlValidationRuleID
			WHERE CaseManagementRequestType.RequestTypeID = @RequestTypeID
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO


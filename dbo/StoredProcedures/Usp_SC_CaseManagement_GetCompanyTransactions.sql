CREATE PROCEDURE [Usp_SC_CaseManagement_GetCompanyTransactions] (@UserID INT)
AS
BEGIN
	SELECT 
		[CaseManagementUserCompanyTransaction].*,
		[CaseManagementClient].Name As CompanyName,
		[CaseManagementClient].Code As CompanyCode
	FROM [CaseManagementUserCompanyTransaction] WITH(NOLOCK)
	INNER JOIN [CaseManagementClient] WITH(NOLOCK) ON [CaseManagementUserCompanyTransaction].ClientID = [CaseManagementClient].ClientID
	WHERE UserID = @UserID
	AND GETDATE() BETWEEN [StartDate] AND [EndDate]
	and IsActive = 1
END

GO


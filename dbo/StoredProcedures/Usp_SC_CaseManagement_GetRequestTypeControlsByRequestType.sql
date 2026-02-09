

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlsByRequestType] (@RequestTypeID int)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
				CaseManagementRequestTypeControl.Label + ' (' + CaseManagementRequestTypeTitle.Name + ')' As [Text],
				CaseManagementRequestTypeControl.RequestTypeControlID As [Value]
			FROM CaseManagementRequestType WITH(NOLOCK)
			INNER JOIN CaseManagementRequestTypeTitle WITH(NOLOCK) ON CaseManagementRequestType.RequestTypeID = CaseManagementRequestTypeTitle.RequestTypeID
			INNER JOIN CaseManagementRequestTypeControl WITH(NOLOCK) ON CaseManagementRequestTypeTitle.RequestTypeTitleID = CaseManagementRequestTypeControl.RequestTypeTitleID
			WHERE (CaseManagementRequestType.RequestTypeID= @RequestTypeID)
			ORDER BY CaseManagementRequestTypeTitle.SortOrder, CaseManagementRequestTypeTitle.Name, CaseManagementRequestTypeControl.SortOrder
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO


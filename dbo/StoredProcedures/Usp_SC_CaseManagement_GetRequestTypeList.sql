

CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeList] (@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT [RequestTypeID] AS Value, CaseManagementRequestType.[Name] + ' ('+ CaseManagementMasterList.Value +')' As [Text]
		FROM CaseManagementRequestType WITH(NOLOCK)
		INNER JOIN CaseManagementMasterList WITH(NOLOCK) ON CaseManagementMasterList.MasterListID = CaseManagementRequestType.EntityID
		WHERE CaseManagementRequestType.ClientID = @ClientID 
		ORDER BY CaseManagementRequestType.[Name], CaseManagementMasterList.Value
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO


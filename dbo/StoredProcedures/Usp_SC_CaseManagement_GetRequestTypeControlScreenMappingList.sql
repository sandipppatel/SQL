


CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControlScreenMappingList] (@ClientID INT)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT 
				[CaseManagementRequestTypeControlScreen].*,
				[CaseManagementRequestType].[Name] AS RequestTypeName,
				[CaseManagementRequestTypeControl].[Label] AS RequestTypeControlName,
				[CaseManagementMasterList].Value AS EntityName
			FROM [CaseManagementRequestTypeControlScreen] WITH(NOLOCK)
			INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON CaseManagementRequestType.RequestTypeID = [CaseManagementRequestTypeControlScreen].RequestTypeID
			INNER JOIN [CaseManagementRequestTypeControl] WITH(NOLOCK) ON [CaseManagementRequestTypeControl].RequestTypeControlID = [CaseManagementRequestTypeControlScreen].RequestTypeControlID
			INNER JOIN CaseManagementMasterList WITH(NOLOCK) ON CaseManagementMasterList.MasterListID = CaseManagementRequestType.EntityID
			WHERE [CaseManagementRequestType].ClientID = @ClientID
	END TRY
    BEGIN CATCH

		EXEC uspErrorHandling

	END CATCH
END

GO


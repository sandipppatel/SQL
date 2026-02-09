

CREATE PROCEDURE [Usp_SC_CaseManagement_GetPendingEmailNotification]
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT 
				[CaseManagementRequest].EntityID,
				[CaseManagementMasterList].Value,
				[CaseManagementMasterList].ClientID,
				[CaseManagementRequestNotification].* 
			FROM [CaseManagementRequest]  WITH(NOLOCK)
			INNER JOIN [CaseManagementRequestNotification] WITH(NOLOCK) ON [CaseManagementRequest].RequestID = [CaseManagementRequestNotification].RequestID
			INNER JOIN [CaseManagementMasterList] WITH(NOLOCK) ON [CaseManagementRequest].EntityID = [CaseManagementMasterList].MasterListID
			WHERE [CaseManagementRequestNotification].[EmailSent] = 0
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO


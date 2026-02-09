

CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetAll_RequestStatusHistory]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-08-2028
-- Description:	Get list of sent email template by ticket
-- EXEC Usp_SC_CaseManagement_GetAll_RequestStatusHistory 1071,16
-- =============================================
@RequestID AS INT = 0,
@StatusID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			c.TenantTemplateTxnID,
			etc.EmailTo,
			etc.EmailSubject,
			etc.EmailBody,
			etc.EmailToCandidateID
		FROM CaseManagementRequestStatusHistory c
		INNER JOIN (
			SELECT 
				MAX(RequestStatusHistoryId) AS MaxRequestStatusHistoryId, 
				TenantTemplateTxnID
			FROM CaseManagementRequestStatusHistory
			WHERE RequestID = @RequestID AND StatusID = @StatusID
			GROUP BY TenantTemplateTxnID
		) AS max_ids
		ON c.RequestStatusHistoryId = max_ids.MaxRequestStatusHistoryId
		INNER JOIN 
			EmailToCandidate etc 
			ON etc.EmailToCandidateID = c.EmailToCandidateID
		WHERE 
			c.RequestID = @RequestID 
			AND c.StatusID = @StatusID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	    ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


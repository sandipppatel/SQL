

CREATE PROCEDURE [Usp_SC_CaseManagement_I_CaseManagementRequestStatusHistory]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 19-08-2024
-- Description:	Insert data in CaseManagementRequestStatusHistory
-- =============================================
@RequestStatusHistoryID AS INT = 0, 
@RequestID AS INT = 0, 
@StatusID AS INT = 0, 
@CreatedBy AS INT = 0,
@EmailToCandidateID AS INT = 0,
@TenantTemplateTxnID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		   INSERT INTO [CaseManagementRequestStatusHistory] 
				(RequestID, 
				StatusID, 
				CreatedBy, 
				CreatedOn,
				EmailToCandidateID,
				TenantTemplateTxnID)                       
			VALUES 
				(@RequestID, @StatusID, @CreatedBy, GETDATE(), @EmailToCandidateID, @TenantTemplateTxnID); 
		COMMIT TRANSACTION;

		SET @RequestStatusHistoryID = IDENT_CURRENT('CaseManagementRequestStatusHistory');

		SELECT @RequestStatusHistoryID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO


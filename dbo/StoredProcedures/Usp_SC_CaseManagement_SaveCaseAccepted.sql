

CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_SaveCaseAccepted]
-- ================================================================================================              
-- Author  :              
-- Created on :             
-- Description : Save Case Accepted By Assigned User            
-- Parameters : 
/* 
	EXEC [Usp_SC_CaseManagement_TicketAcceptedByAssignedUser] 
	@CompanyID=1, 
	@RequestID=0, 
	@AcceptedUserID=0
*/
            
-- Update History :-           
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 03/06/2025              
 -- Description: added CaseManagementAcceptRequestUserTxn table.
 
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 17/07/2025             
 -- Description: added @ParentClientID in the AppConfig where condition.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 21/07/2025             
 -- Description: added parameter @ClientName.
-- =================================================================================================
@ClientName VARCHAR(200) = NULL,
@RequestID INT = 0,
@AcceptedByID INT = 0,
@CC VARCHAR(MAX) = NULL
AS
BEGIN
	BEGIN TRAN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ParentClientID INT
		DECLARE @ClientID INT
		DECLARE @StatusID INT		

		SELECT @ClientID = ClientID	
		FROM [CaseManagementRequest] 
		INNER JOIN [CaseManagementRequestType] 
		ON [CaseManagementRequestType].RequestTypeID = [CaseManagementRequest].RequestTypeID
		WHERE [CaseManagementRequest].RequestID = @RequestID

		SELECT @ParentClientID = ParentClientID 
		FROM CaseManagementClient WITH(NOLOCK)
		Where ClientID = @ClientID

		SELECT @StatusID = KeyValue 
		FROM AppConfig WITH(NOLOCK) 
		WHERE KeyText = @ClientName + 'CM.Status.Accept-In-Progress' 
		AND ClientID = @ParentClientID;
		
		INSERT INTO CaseManagementAcceptRequestUserTxn(
			RequestID, 
			AcceptedUserID
		)
		VALUES(
			@RequestID, 
			@AcceptedByID
		)

		IF @StatusID IS NOT NULL
		BEGIN
			UPDATE [CaseManagementRequest] 
			SET 
				AcceptedBy = @AcceptedByID, 
				StatusID = @StatusID,
				AcceptedOn = GETDATE(),
				CC = 
					CASE 
						WHEN CC IS NOT NULL AND LTRIM(RTRIM(CC)) <> '' THEN CC + ',' + @CC
						ELSE @CC
					END
			WHERE [RequestID] = @RequestID
		END

		--INSERT INTO [CaseManagementRequestNote] (RequestID, Note, CreatedByID)
		--	VALUES (@RequestID, 'Accepted by "FIND username and put it here"', @AccepteddBy)

		INSERT INTO [CaseManagementRequestStatusHistory] (
			RequestID,
			StatusID,
			CreatedBy, 
			CreatedOn
		) 
		VALUES (
			@RequestID, 
			@StatusID, 
			@AcceptedByID, 
			GETDATE()
		)

		COMMIT TRAN

		SELECT @StatusID
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		EXEC uspErrorHandling
	END CATCH

END

GO


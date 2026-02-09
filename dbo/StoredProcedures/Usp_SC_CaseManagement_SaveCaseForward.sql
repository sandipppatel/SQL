

CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_SaveCaseForward]  
-- ================================================================================================          
-- Author  :         
-- Created on :           
-- Description : Save Case Forward     
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveCaseForward]    
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 30/05/2025        
 -- Description: added @ReasonText parameter  
 
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 17/07/2025             
 -- Description: added @ParentClientID in the AppConfig where condition.

 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 21/07/2025             
 -- Description: added parameter @ClientName.
-- ================================================================================================= 
@ClientName VARCHAR(200) = NULL,
 @RequestID INT = 0,  
 @CreatedByID INT,  
 @ReasonID NVARCHAR(MAX),  
 @Other NVARCHAR(MAX),  
 @AssignedToIDs NVARCHAR(MAX), 
 @AssignedToName NVARCHAR(MAX),
 --@ForwardToIDs NVARCHAR(MAX),  
 @ForwardToName NVARCHAR(MAX),  
 @CC NVARCHAR(MAX)  
AS  
BEGIN  
	BEGIN TRAN  
	BEGIN TRY  
		SET NOCOUNT ON;  
		DECLARE @ParentClientID INT
		DECLARE @ClientID INT  
		DECLARE @StatusID INT  
		DECLARE @ReasonText NVARCHAR(MAX)

		SELECT @ClientID = ClientID   
		FROM [CaseManagementRequest] WITH(NOLOCK)  
		INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) 
		ON [CaseManagementRequestType].RequestTypeID = [CaseManagementRequest].RequestTypeID  
		WHERE [CaseManagementRequest].RequestID = @RequestID  

		SELECT @ParentClientID = ParentClientID 
		FROM CaseManagementClient WITH(NOLOCK)
		Where ClientID = @ClientID
		
		SELECT @StatusID = KeyValue 
		FROM AppConfig WITH(NOLOCK)   
		WHERE KeyText = @ClientName + 'CM.Status.Forward-Closed'
		AND ClientID = @ParentClientID;
		
		SELECT @ReasonText = Value 
		FROM CaseManagementMasterList WITH(NOLOCK)
		WHERE MasterListID = @ReasonID

		IF(@StatusID>0)  
		BEGIN  
			UPDATE [CaseManagementRequest] 
			SET RejectedBy = @CreatedByID,   
				StatusID = @StatusID,  
				RejectedOn = GETDATE(),  
				AssignedTo = @AssignedToIDs,  
				AssignedToName = @AssignedToName  
			WHERE [RequestID] = @RequestID  
  
			INSERT INTO [CaseManagementRequestForward] (
				RequestID, 
				Reason, 
				ReasonOther, 
				[To], 
				CC, 
				CreatedBy, 
				CreatedOn
				)  
			VALUES (
				@RequestID, 
				@ReasonText, 
				@Other, 
				@ForwardToName, 
				@CC, 
				@CreatedByID, 
				GETDATE()
			)  
    
			SELECT @@IDENTITY  
		END  
		ELSE  
		BEGIN  
			SELECT 0  
		END  
		
		INSERT INTO [CaseManagementRequestStatusHistory] (
			RequestID,
			StatusID,
			CreatedBy, 
			CreatedOn
		) 
		VALUES (
			@RequestID, 
			@StatusID, 
			@CreatedByID, 
			GETDATE()
		)

		COMMIT TRAN  
	END TRY  
	BEGIN CATCH  
		ROLLBACK TRAN  
		EXEC uspErrorHandling
	END CATCH    
END

GO


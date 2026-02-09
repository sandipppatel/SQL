
  
    
CREATE PROCEDURE [Usp_SC_CaseManagement_CP_SaveCaseDetail]    
-- ================================================================================================            
-- Author  : Hrishikesh Nangare           
-- Created on : 27/06/2024             
-- Description : Save Case Detail        
-- Parameters : EXEC [Usp_SC_CaseManagement_CP_SaveCaseDetail]      
          
-- Update History :-          
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 05/03/2025          
 -- Description: Replaced individual parameters with a @CaseDetails    
-- =================================================================================================    
@RequestID INT,    
@CaseDetails CaseDetailType READONLY
AS    
BEGIN    
	BEGIN TRAN    
	BEGIN TRY    
		SET NOCOUNT ON;   
		
			-- Declare a table variable to store new RequestDetailIDs
			DECLARE @InsertedIDs TABLE (RequestDetailID INT, [Key] INT)

			-- Insert new case details if they do not exist
			INSERT INTO [CaseManagementRequestDetail] 
			(
				RequestID, 
				[Key], 
				[Value], 
				CreatedBy, 
				CreatedOn
			)    
			OUTPUT INSERTED.RequestDetailID, 
			INSERTED.[Key] INTO @InsertedIDs
			SELECT 
				@RequestID, 
				cd.[Key], 
				cd.[Value], 
				cd.CreatedByID, 
				GETDATE()
			FROM @CaseDetails cd
			WHERE NOT EXISTS (
				SELECT 1 FROM [CaseManagementRequestDetail] rd
				WHERE rd.RequestID = @RequestID 
				AND rd.[Key] = cd.[Key]
			);

			-- Update existing case details
			UPDATE rd
			SET rd.[Value] = cd.[Value],     
				rd.UpdatedBy = cd.CreatedByID,     
				rd.UpdatedOn = GETDATE()    
			FROM [CaseManagementRequestDetail] rd
			INNER JOIN @CaseDetails cd
				ON rd.[Key] = cd.[Key] 
				AND rd.RequestID = @RequestID;

			-- Insert Message-Type Notes
			INSERT INTO CaseManagementRequestNote (RequestID, Note, CreatedByID, CreatedOn)
			SELECT 
				@RequestID, 
				c.[Value], 
				c.CreatedByID, 
				GETDATE()
			FROM @CaseDetails c
			WHERE EXISTS (
				SELECT 1 FROM CaseManagementRequestTypeControl
				WHERE RequestTypeControlID = c.[Key] AND Label = 'Message'
			);

			-- Insert Files if any exist
			INSERT INTO [CaseManagementRequestDetailFile] (RequestDetailID, [File], [FileName], UploadedBy, UploadDate)
			SELECT 
				COALESCE(rd.RequestDetailID, i.RequestDetailID), 
				cd.[File], 
				cd.[Value], 
				cd.CreatedByID, 
				GETDATE()
			FROM @CaseDetails cd
			LEFT JOIN [CaseManagementRequestDetail] rd
				ON rd.[Key] = cd.[Key] AND rd.RequestID = @RequestID
			LEFT JOIN @InsertedIDs i
				ON i.[Key] = cd.[Key]
			WHERE cd.[File] IS NOT NULL;

			COMMIT TRAN    

			-- Return all inserted RequestDetailIDs
			SELECT RequestDetailID, RequestID FROM [CaseManagementRequestDetail] WHERE RequestID = @RequestID;     
	END TRY    
	BEGIN CATCH    
		ROLLBACK TRAN    
		EXEC uspErrorHandling    
	END CATCH      
END

GO


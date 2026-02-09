CREATE PROCEDURE [Usp_SC_CaseManagement_SaveUserRequestTxn]
-- ================================================================================================          
-- Author  : Haresh Kyada          
-- Created on :           
-- Description : Save Case Detail      
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveUserRequestTxn] @RequestID=0, @UserID=0, @ClientID=0   
        
-- Update History :-        
 -- Updated By:   
 -- Updated On:   
 -- Description:        
-- =================================================================================================  
 @RequestID INT = 0,    
 @UserID INT=0,    
 @ClientID INT=0    
AS    
BEGIN    
		BEGIN TRAN    
		BEGIN TRY    
			SET NOCOUNT ON;    
			DECLARE @ID INT=0   
			
			IF NOT EXISTS(select 1 FROM CaseManagementUserRequestTxn WHERE RequestID=@RequestID)    
			BEGIN    
				INSERT INTO CaseManagementUserRequestTxn(RequestID,UserID,ClientID)     
				VALUES (@RequestID, @UserID, @ClientID)    
				
				SET @ID = @@IDENTITY     
			END   
			
			COMMIT TRAN      
			SELECT @ID    
		END TRY    
		BEGIN CATCH    
			ROLLBACK TRAN    
			EXEC uspErrorHandling     
		END CATCH     
END

GO


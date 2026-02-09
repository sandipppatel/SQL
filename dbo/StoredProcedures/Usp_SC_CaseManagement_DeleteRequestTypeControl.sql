CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_DeleteRequestTypeControl]    
-- ================================================================================================                          
-- Author  :                          
-- Created on :                           
-- Description : Delete Request Type Control                  
-- Parameters :     
 /*    
  EXEC [Usp_SC_CaseManagement_DeleteRequestTypeControl]     
  @ID=20    
 */                  
                        
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                       
 -- Updated On: 04/07/2025                        
 -- Description: Added condition for check record present in the CaseManagementRequestDetail table.       
-- =================================================================================================     
@ClientID INT=0,  
@ID INT = 0 ,
@IsRangamUser BIT=0
AS      
BEGIN      
      
	BEGIN TRAN      
	BEGIN TRY     
		SET NOCOUNT ON;    
  
		IF EXISTS (
				SELECT 1 FROM CaseManagementRequestDetail
				WHERE [Key] = @ID)
		BEGIN
			ROLLBACK TRAN;
			SELECT 0; 
			RETURN;
		END

		DELETE FROM [CaseManagementRequestTypeControl]     
		WHERE [CaseManagementRequestTypeControl].RequestTypeControlID = @ID and ClientID=@ClientID;      
       
		COMMIT TRAN      
        
		SELECT @ID;      
	END TRY      
	BEGIN CATCH          
		ROLLBACK TRAN        
		EXEC uspErrorHandling        
	END CATCH      
END

GO


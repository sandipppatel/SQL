CREATE PROCEDURE [Usp_SC_CaseManagement_DeleteTicketTemplate] 
-- ================================================================================================                                      
-- Author  :                                     
-- Created on :                                   
-- Description : Delete Ticket Template                                 
-- Parameters : EXEC [Usp_SC_CaseManagement_DeleteTicketTemplate] 14, 7  

-- Update History :-              
 -- Updated By: Hrishikesh Nangare              
 -- Updated On: 5/12/2024             
 -- Description: added parameter @CompanyID - For company wise ticketing system.    
-- ================================================================================================= 
 @CompanyID TINYINT = 0,
 @ID INT = 0        
AS    
BEGIN    
    
    BEGIN TRAN    
    BEGIN TRY       
        SET NOCOUNT ON;    

        DELETE FROM CaseManagementMasterListEmailTemplateTxn 
		WHERE MasterListEmailTemplateTxnID = @ID
		AND CompanyID = @CompanyID;   
            
        COMMIT TRAN    
        SELECT 1    
    END TRY    
    BEGIN CATCH  
        ROLLBACK TRAN;    

        EXEC uspErrorHandling    
        SELECT -1  
    END CATCH    
END

GO


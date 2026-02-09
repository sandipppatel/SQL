CREATE PROCEDURE [Usp_SC_CaseManagement_GetTicketTemplateByID]
-- ================================================================================================                                      
-- Author  : Hrishikesh Nangare                                     
-- Created on : 28/08/2024                                   
-- Description : Get Ticket Template By ID                                  
-- Parameters : EXEC [Usp_SC_CaseManagement_GetTicketTemplateByID] 14, 7  

-- Update History :-              
 -- Updated By: Hrishikesh Nangare              
 -- Updated On: 5/12/2024             
 -- Description: added parameter @CompanyID - For company wise ticketing system.    
-- ================================================================================================= 
@CompanyID TINYINT = 0,
@ID INT = 0
AS
BEGIN
		BEGIN TRY
		SET NOCOUNT ON; 
			SELECT 
				MasterListEmailTemplateTxnID
				,StagesID
				,StatusMasterListID AS StatusID
				,TenantTemplateTxnID
				,CategoryID
				,EntityID
				,RequestTypeID
				,CAST(IsInternalUser AS INT) AS IsInternalUser 
			FROM CaseManagementMasterListEmailTemplateTxn WITH(NOLOCK) 
			WHERE MasterListEmailTemplateTxnID = @ID
			AND CompanyID = @CompanyID;
		END TRY
		BEGIN CATCH
			EXEC uspErrorHandling
		END CATCH
END

GO


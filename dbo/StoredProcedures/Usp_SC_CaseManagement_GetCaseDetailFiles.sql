CREATE PROCEDURE [Usp_SC_CaseManagement_GetCaseDetailFiles]  
-- ================================================================================================            
-- Author  : Haresh Kyada            
-- Created on :             
-- Description : Get Case Detail Files By Request Detail ID         
-- Parameters : EXEC [Usp_SC_CaseManagement_GetCaseDetail] @RequestDetailID=       
          
-- Update History :-          
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 22/05/2024           
 -- Description: Added IF condition             
-- =================================================================================================     
@RequestDetailID INT    
AS    
BEGIN    
		BEGIN TRY    
		SET NOCOUNT ON;    
			IF(@RequestDetailID > 0)    
			BEGIN    
				SELECT     
					RequestDetailFileID, RequestDetailID, [FileName], UploadDate, UploadedBy    
					FROM [CaseManagementRequestDetailFile]    
					Where [CaseManagementRequestDetailFile].RequestDetailID =  @RequestDetailID    
			END    
		END TRY    
		BEGIN CATCH    
			EXEC uspErrorHandling    
		END CATCH    
END

GO


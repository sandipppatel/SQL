  
      
CREATE PROCEDURE [Usp_SC_CaseManagement_DeleteMasterList]  
-- ================================================================================================                        
-- Author  : Haresh Kyada                        
-- Created on :                         
-- Description : Delete Master List                   
-- Parameters :   
 /*  
  EXEC [Usp_SC_CaseManagement_DeleteMasterList]   
  @CompanyID=2,  
  @ID=20  
 */                
                      
-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 28/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system       
-- =================================================================================================   
@ClientID INT = 0,  
@ID INT = 0  
,@IsRangamUser BIT=0
AS      
BEGIN     
  BEGIN TRAN      
  BEGIN TRY      
       
   -- SET NOCOUNT ON added to prevent extra result sets from      
   -- interfering with SELECT statements.      
   SET NOCOUNT ON;      
     
   IF EXISTS (SELECT 1   
    FROM CaseManagementMasterListRequestTypeTxn   CMML
	INNER JOIN CaseManagementMasterList CM ON CM.MasterListID=CMML.MasterListID
    WHERE cmml.MasterListID = @ID 
	AND ((@IsRangamUser=0 AND CM.ClientID=@ClientID)
	OR(@IsRangamUser=1 AND 1=1)))  
   BEGIN  
		DELETE FROM CaseManagementMasterListRequestTypeTxn   
		WHERE MasterListID = @ID AND MasterListID IN(SELECT CM.MasterListID   
		FROM CaseManagementMasterListRequestTypeTxn   CMML
		INNER JOIN CaseManagementMasterList CM ON CM.MasterListID=CMML.MasterListID
		WHERE cmml.MasterListID = @ID 
		AND ((@IsRangamUser=0 AND CM.ClientID=@ClientID)
		OR(@IsRangamUser=1 AND 1=1))   )
   END  
  
   DELETE FROM CaseManagementMasterList   
   WHERE MasterListID = @ID 
	AND ((@IsRangamUser=0 AND ClientID=@ClientID)
	OR(@IsRangamUser=1 AND 1=1))   
        
   COMMIT TRAN      
   SELECT 1      
  END TRY      
  BEGIN CATCH            
   ROLLBACK TRAN          
   EXEC uspErrorHandling      
   SELECT -1       
  END CATCH      
END

GO


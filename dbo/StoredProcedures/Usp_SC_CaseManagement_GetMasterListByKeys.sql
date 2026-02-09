CREATE PROCEDURE [Usp_SC_CaseManagement_GetMasterListByKeys]  
-- ================================================================================================      
-- Author  : Haresh Kyada      
-- Created on :       
-- Description : Get Master List By Keys      
-- Parameters : EXEC [Usp_SC_CaseManagement_GetMasterListByKeys] @ClientID=1, @Keys='PrefferedCommunication,PerformWorkDDL', @CategoryID=2  
    
-- Update History :-    
 -- Updated By: Hrishikesh Nangare    
 -- Updated On: 16/05/2024     
 -- Description: added @CategoryID. Update filter condition     
   
-- Update History :-          
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 2/12/2024           
 -- Description: added parameter @CompanyID - For company wise ticketing system.     
-- =================================================================================================  
@CompanyID TINYINT=0,  
@ClientID INT  
,@Keys VARCHAR(max) = ''  
,@CategoryID INT  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;      
  
  SELECT   
   MasterListID,   
   Name,   
   Value,   
   SortOrder,   
   CaseManagementTicketCategoryMasterID  
  FROM CaseManagementMasterList WITH(NOLOCK)  
  WHERE [Name] IN (SELECT ID FROM DBO.fnStringToStringArray(@Keys))   
  AND IsActive = 1  
  AND ClientID = @ClientID   
  AND CaseManagementTicketCategoryMasterID = @CategoryID  
  --AND CompanyID=@CompanyID  
  ORDER BY SortOrder  
 END TRY  
    BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH  
END

GO


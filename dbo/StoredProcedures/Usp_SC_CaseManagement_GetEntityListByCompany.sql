CREATE PROCEDURE [Usp_SC_CaseManagement_GetEntityListByCompany]         
-- ================================================================================================            
-- Author  : Haresh Kyada            
-- Created on :             
-- Description : Get Entity List By Company            
-- Parameters : EXEC [Usp_SC_CaseManagement_GetEntityListByCompany] @ClientID=1, @CategoryID=2        
          
-- Update History :-          
 -- Updated By: Hrishikesh Nangare          
 -- Updated On: 17/05/2024           
 -- Description: added @CategoryID. Update filter condition   
   
 -- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 29/11/2024                         
 -- Description: Added parameter @CompanyID - For company wise ticketing system.         
-- =================================================================================================           
@CompanyID TINYINT = 0,     
@ClientID INT = 0,          
@CategoryID INT = 0   
AS              
BEGIN               
  BEGIN TRY              
  SET NOCOUNT ON;         
   SELECT               
    CAST(MasterListID AS NVARCHAR(10)) AS value              
    ,Value AS text              
    FROM CaseManagementMasterList WITH(NOLOCK)               
    WHERE Name = 'Entity'       
    AND ClientID = @ClientID              
    AND CaseManagementMasterList.IsActive = 1         
    AND CaseManagementTicketCategoryMasterID = @CategoryID    
    --AND CompanyID = @CompanyID  --not require client wise filter already apply
    ORDER BY SortOrder    
  END TRY              
  BEGIN CATCH              
   EXEC uspErrorHandling              
  END CATCH              
END

GO


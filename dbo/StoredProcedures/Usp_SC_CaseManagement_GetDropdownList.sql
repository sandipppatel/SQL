CREATE PROCEDURE [Usp_SC_CaseManagement_GetDropdownList]  
                     
-- ============================================================================================                  
-- Author  : Haresh Kyada                  
-- Created on :                   
-- Description : Get Dropdown List                  
-- Parameters :   
/*  
 EXEC [Usp_SC_CaseManagement_GetDropdownList]   
 @CompanyID=1,  
 @ClientID = 20,                    
 @Key='Status',                
 @CategoryID= 4,            
 @ParentMasterListID= 1949         
*/  
                
-- Update History :-                
 -- Updated By: Hrishikesh Nangare                
 -- Updated On: 15/05/2024                 
 -- Description: added @CategoryID. Update filter condition                
            
 -- Updated By: Vaibhavi Raval                
 -- Updated On: 21/05/2024                 
 -- Description: added @ParentMasterListID for stages filter on status      
   
 -- Updated By: Hrishikesh Nangare               
 -- Updated On: 28/11/2024                 
 -- Description: Added parameter @CompanyID - For company wise ticketing system      
-- ==============================================================================================                 
 @CompanyID TINYINT = 0,  
 @ClientID INT = 0,                    
 @Key nvarchar(100),                
 @CategoryID INT = 0,            
 @ParentMasterListID INT = 0       
AS                    
BEGIN                      
  BEGIN TRY                    
  SET NOCOUNT ON;              
   SELECT                   
    CAST(CaseManagementMasterList.MasterListID AS NVARCHAR(10)) AS value,                    
    CaseManagementMasterList.Value AS text,                    
    ISNULL(CaseManagementMasterList.IsDefaultSelected, 0) As IsSelected          
    ,SortOrder          
    FROM CaseManagementMasterList WITH(NOLOCK)                    
    WHERE ClientID = @ClientID             
    AND CaseManagementMasterList.Name = @Key                    
    AND CaseManagementMasterList.IsActive = 1               
    AND (CaseManagementTicketCategoryMasterID = @CategoryID OR CaseManagementTicketCategoryMasterID IS NULL)            
    AND ((@ParentMasterListID > 0 AND @Key = 'Status' AND ParentMasterListID = @ParentMasterListID) OR  (@ParentMasterListID = 0 AND @Key <> 'Status' AND 1=1))            
    --AND(CaseManagementMasterList.CompanyID=@CompanyID)  
    ORDER BY SortOrder ASC           
  END TRY                    
  BEGIN CATCH                    
   EXEC uspErrorHandling                    
  END CATCH                    
END

GO


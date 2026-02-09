
CREATE PROCEDURE [Usp_SC_CaseManagement_GetCategoryListByCompany]             
-- ================================================================================================                
-- Author  : Hrishikesh Nangare                
-- Created on : 17/05/2024            
-- Description : Get Category ListBy Company                
-- Parameters : EXEC [Usp_SC_CaseManagement_GetCategoryListByCompany] 1, 0                
-- =================================================================================================            
@ClientID INT = 0
AS            
BEGIN            
  BEGIN TRY        
  SET NOCOUNT ON;           
   IF(@ClientID > 0)          
   BEGIN         
    SELECT                   
     CAST(CaseManagementTicketCategoryMasterID AS NVARCHAR(50)) AS value                  
     ,CategoryName AS text                  
     FROM CaseManagementTicketCategoryMaster WITH(NOLOCK)                   
     WHERE ClientID = @ClientID              
   END     
  END TRY            
  BEGIN CATCH            
   EXEC uspErrorHandling            
  END CATCH            
END

GO


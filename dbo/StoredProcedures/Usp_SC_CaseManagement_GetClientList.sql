  
      
      
CREATE PROCEDURE [Usp_SC_CaseManagement_GetClientList]       
-- ================================================================================================                          
-- Author  : Haresh Kyada                          
-- Created on :                           
-- Description : Get Client List                    
-- Parameters : EXEC [Usp_SC_CaseManagement_GetClientList] @ClientID = 4                  
                        
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 14/06/2024                         
 -- Description: Remove @EntityID parameter & remove filter condition.                        
-- =================================================================================================       
  
@IsRangamUser bit,  
@ClientID INT = 0  
AS        
BEGIN        
  BEGIN TRY        
  SET NOCOUNT ON;        
    IF(@IsRangamUser = 1)      
    BEGIN   
      SELECT  
      CAST(CMC.ClientID AS VARCHAR(50)) AS value,         
       CMC.Name As [text]        
       FROM [CaseManagementClient] CMC WITH(NOLOCK)        
       INNER JOIN [ClientMaster] CM WITH(NOLOCK)       
       ON CM.ClientID = CMC.ParentClientID       
       ORDER BY CM.ClientName            
    END   
    ELSE  
    BEGIN  
      SELECT  
      CAST(CMC.ClientID AS VARCHAR(50)) AS value,         
        CMC.Name  As [text]        
       FROM [CaseManagementClient] CMC WITH(NOLOCK)        
       INNER JOIN [ClientMaster] CM WITH(NOLOCK)       
       ON CM.ClientID = CMC.ParentClientID        
       WHERE CMC.ClientID = @ClientID       
       ORDER BY CM.ClientName  
    END  
  END TRY        
  BEGIN CATCH        
    EXEC uspErrorHandling        
  END CATCH        
END

GO


CREATE PROCEDURE [Usp_SC_CaseManagement_GetAll_DD_CaseManagementClient]         
-- =============================================          
-- Author:  Suchit Khunt          
-- Create date: 14-06-2023         
-- Description: Get case management for dropdown           
-- EXEC Usp_SC_CaseManagement_GetAll_DD_CaseManagementClient        
-- =============================================          
AS              
BEGIN          
SET NOCOUNT ON;          
 BEGIN TRY            
  SELECT CAST(CMC.ClientID AS NVARCHAR(MAX)) AS value, CMC.Name AS text       
  FROM CaseManagementClient CMC WITH(NOLOCK)      
  INNER JOIN ClientMaster CM WITH(NOLOCK)      
   ON CM.ClientID = CMC.ParentClientID;        
           
 END TRY          
 BEGIN CATCH           
     EXEC uspErrorHandling;          
 END CATCH;          
SET NOCOUNT OFF;          
END

GO




CREATE PROCEDURE [Usp_SC_CaseManagement_CP_DD_TicketFor]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 27-06-2024      
-- Description: Dropdown list for ticket for      
-- EXEC Usp_SC_CaseManagement_CP_DD_TicketFor 1      
-- =============================================      
@ClientID AS INT = 0,  
@CategoryName AS NVARCHAR(500) = NULL  
AS      
BEGIN      
SET NOCOUNT ON;      
 BEGIN TRY      
   SELECT       
   CMML.Value as text,    
   CAST(CMML.MasterListID AS NVARCHAR(10)) as value       
   FROM CaseManagementMasterList CMML WITH(NOLOCK)  
   LEFT JOIN CaseManagementTicketCategoryMaster CMTCM WITH(NOLOCK)  
 ON CMML.CaseManagementTicketCategoryMasterID = CMTCM.CaseManagementTicketCategoryMasterID  
  WHERE Name = 'Entity' AND (@CategoryName IS NULL OR CMTCM.CategoryName = @CategoryName)  
  AND CMML.ClientID = @ClientID AND CMML.IsActive = 1;      
 END TRY      
 BEGIN CATCH      
     IF @@TRANCOUNT > 0      
         ROLLBACK TRANSACTION;      
     EXEC uspErrorHandling;      
 END CATCH;      
SET NOCOUNT OFF;      
END

GO


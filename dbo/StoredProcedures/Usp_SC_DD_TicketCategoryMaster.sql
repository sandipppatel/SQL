
  
CREATE PROCEDURE [Usp_SC_DD_TicketCategoryMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 11-06-2024
-- Description: Get ticket category
-- EXEC Usp_SC_DD_TicketCategoryMaster 4
-- =============================================  
@ClientID AS INT = 0  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  

 SELECT 
	CAST(CaseManagementTicketCategoryMasterID AS NVARCHAR(50)) AS value,
	CategoryName AS text
 FROM CaseManagementTicketCategoryMaster WITH(NOLOCK)
 WHERE ClientID = @ClientID;
  
END

GO


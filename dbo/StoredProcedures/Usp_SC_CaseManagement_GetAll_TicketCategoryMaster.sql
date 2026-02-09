
CREATE PROCEDURE [Usp_SC_CaseManagement_GetAll_TicketCategoryMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 09-06-2024  
-- Description: Get all ticket category  
-- EXEC Usp_SC_CaseManagement_GetAll_TicketCategoryMaster @ClinetID = 1, 0 
-- =============================================  
@ClinetID AS INT = NULL,
@IsRangamUser AS BIT = 0
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
    SELECT   
        CMTC.CaseManagementTicketCategoryMasterID,  
        CMTC.CategoryName,  
        CMTC.CreatedDate,  
        CMTC.CreatedBy,  
        CMTC.ClientID,
		CMC.Name AS ClientName
    FROM   
        CaseManagementTicketCategoryMaster CMTC WITH(NOLOCK) 
		LEFT JOIN CaseManagementClient CMC WITH(NOLOCK) ON CMTC.ClientID = CMC.ClientID
    WHERE 
        (@IsRangamUser = 1) OR (CMTC.ClientID = @ClinetID);  
END

GO


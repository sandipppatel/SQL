    
            
CREATE PROCEDURE [Usp_SC_CaseManagement_Get_TicketCategoryMaster]        
-- =============================================        
-- Author:  Suchit Khunt        
-- Create date: 09-06-2024        
-- Description: Get ticket category        
-- EXEC Usp_SC_CaseManagement_Get_TicketCategoryMaster @TicketCategoryMasterID = 1        
-- =============================================        
@TicketCategoryMasterID AS INT = NULL ,  
@ClientID INT=0
,@IsRangamUser BIT=0
AS        
BEGIN        
 -- SET NOCOUNT ON added to prevent extra result sets from        
 -- interfering with SELECT statements.        
 SET NOCOUNT ON;        
        
    SELECT TOP 1        
  CMTC.CaseManagementTicketCategoryMasterID,        
  CMTC.CategoryName,        
  CMTC.CreatedDate,        
  CMTC.CreatedBy,        
  CMTC.ClientID        
 FROM         
  CaseManagementTicketCategoryMaster CMTC WITH(NOLOCK)        
 WHERE CMTC.CaseManagementTicketCategoryMasterID = @TicketCategoryMasterID  
 AND ((@IsRangamUser=0 AND ClientID=@ClientID)
	OR(@IsRangamUser=1 AND 1=1));        
END

GO


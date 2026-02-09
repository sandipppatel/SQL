CREATE PROCEDURE [Usp_SC_CaseManagement_Get_MasterListById]      
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 10-06-2024      
-- Description: get case management master list by id      
-- EXEC Usp_SC_CaseManagement_Get_MasterListById 14, 2002      
    
-- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 2/12/2024             
 -- Description: added parameter @CompanyID - For company wise ticketing system.       
-- =============================================      
@ClientID TINYINT=0,    
@MasterListID AS INT = 0   
,@IsRangamUser BIT=0
AS      
BEGIN      
  BEGIN TRY         
   -- SET NOCOUNT ON added to prevent extra result sets from      
   -- interfering with SELECT statements.      
   SET NOCOUNT ON;      
      
   SELECT       
    CMML.MasterListID      
    ,CMML.Name      
    ,CMML.Value      
    ,CMML.SortOrder       
    ,CMML.IsActive      
    ,CMML.EntryTypeID      
    ,CMML.ClientID      
    ,CMML.Code      
    ,CMML.IsDefaultSelected      
    ,CMML.SubCode      
    ,CMML.DisplayName      
    ,CMML.CaseManagementTicketCategoryMasterID      
    ,CMML.ParentMasterListID        
   FROM CaseManagementMasterList CMML WITH(NOLOCK)      
   WHERE CMML.MasterListID = @MasterListID    
   AND ((@IsRangamUser=0 AND CMML.ClientID=@ClientID)
	OR(@IsRangamUser=1 AND 1=1));       
          END TRY    
  BEGIN CATCH    
   EXEC uspErrorHandling;       
  END CATCH      
END

GO


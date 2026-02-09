CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeById]    
    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 2024 06 07    
-- Description: Get request type by id.    
-- EXEC Usp_SC_CaseManagement_GetRequestTypeById 4, 1161, 1    
    
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 3/12/2024                         
 -- Description: Added parameter @CompanyID - For company wise ticketing system   
 
 -- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 01/04/2025                         
 -- Description: Added table CaseManagementMasterList in the join statement. 
-- =============================================    
@ClientID INT = 0,    
@RequestTypeID INT = 0,
@IsRangamUser BIT=0  
AS    
BEGIN    
	-- SET NOCOUNT ON added to prevent extra result sets from    
	-- interfering with SELECT statements.    
	SET NOCOUNT ON;    
	
	SELECT     
		cmml.CaseManagementTicketCategoryMasterID,
		cmrt.RequestTypeID,    
		cmrt.EntityID,    
		cmrt.Name,    
		cmrt.IsActive,    
		cmrt.AccessByRoles,    
		cmrt.AssignedTo,    
		cmrt.ClientID    
	FROM CaseManagementRequestType cmrt WITH(NOLOCK) 
	INNER JOIN CaseManagementMasterList cmml
	ON cmml.MasterListID = cmrt.EntityID
	WHERE cmrt.RequestTypeID = @RequestTypeID    
	AND ((@IsRangamUser=0 AND cmrt.ClientID=@ClientID)
		OR(@IsRangamUser=1 AND 1=1))
END

GO


CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeControl]    
-- ================================================================================================                
-- Author  :              
-- Created on :                 
-- Description : Get Request Type Control                
-- Parameters : EXEC [Usp_SC_CaseManagement_GetRequestTypeControl] @ClientID=1, @ID=2051, @IsRangamUser=1     
              
-- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 2/12/2024             
 -- Description: added parameter @CompanyID - For company wise ticketing system.    
 
 -- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 24/03/2025             
 -- Description: added RequestTypeID in the select statement.  
-- =================================================================================================      
@ClientID TINYINT=0,    
@ID INT = 0 ,
@IsRangamUser BIT=0
AS    
BEGIN    
    
 BEGIN TRY    
    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  -- interfering with SELECT statements.    
  SET NOCOUNT ON;    
  SELECT     
	CaseManagementRequestType.RequestTypeID, 
    CaseManagementRequestType.Name AS RequestTypeName,    
    CaseManagementRequestTypeTitle.Name AS [CaseManagementRequestTypeTitle],    
    CaseManagementControlValidationRule.Name As ValidationRuleName,    
    CaseManagementControlValidationRule.[Rule] As ValidationRuleFormula,    
    CaseManagementRequestTypeControl.*    
   FROM CaseManagementRequestType WITH(NOLOCK)    
   INNER JOIN CaseManagementRequestTypeTitle WITH(NOLOCK) 
   ON CaseManagementRequestType.RequestTypeID = CaseManagementRequestTypeTitle.RequestTypeID    
   INNER JOIN CaseManagementRequestTypeControl WITH(NOLOCK) 
   ON CaseManagementRequestTypeTitle.RequestTypeTitleID = CaseManagementRequestTypeControl.RequestTypeTitleID    
   LEFT JOIN CaseManagementControlValidationRule WITH(NOLOCK) 
   ON CaseManagementControlValidationRule.ControlValidationRuleID = CaseManagementRequestTypeControl.ControlValidationRuleID    
   WHERE CaseManagementRequestTypeControl.RequestTypeControlID = @ID   
   AND ((@IsRangamUser=0 AND CaseManagementRequestType.ClientID=@ClientID)
		OR(@IsRangamUser=1 AND 1=1))  
  
 END TRY    
    BEGIN CATCH    
    
  EXEC uspErrorHandling    
 END CATCH    
END

GO


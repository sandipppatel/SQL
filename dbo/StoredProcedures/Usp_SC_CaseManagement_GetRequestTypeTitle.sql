CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeTitle]    
-- ================================================================================================                          
-- Author  :                          
-- Created on :                           
-- Description : Get Request Type Title                   
-- Parameters :     
 /*    
  EXEC [Usp_SC_CaseManagement_GetRequestTypeTitle]     
  @CompanyID=2,    
  @ID=20    
 */                  
                        
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 3/12/2024                         
 -- Description: Added parameter @CompanyID - For company wise ticketing system         
-- =================================================================================================     
@ClientID TINYINT = 0,     
@ID INT = 0,
@IsRangamUser BIT=0
AS    
BEGIN    
 BEGIN TRY    
    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  -- interfering with SELECT statements.    
  SET NOCOUNT ON;    
  SELECT     
    [CaseManagementRequestType].Name AS RequestTypeName,    
    [CaseManagementRequestTypeTitle].*    
   FROM [CaseManagementRequestType]    
   INNER JOIN [CaseManagementRequestTypeTitle]     
   ON [CaseManagementRequestType].RequestTypeID = [CaseManagementRequestTypeTitle].RequestTypeID    
   WHERE [CaseManagementRequestTypeTitle].RequestTypeTitleID = @ID    
    AND ((@IsRangamUser=0 AND CaseManagementRequestTypeTitle.ClientID=@ClientID)
		OR(@IsRangamUser=1 AND 1=1))  
 END TRY    
    BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH    
END

GO


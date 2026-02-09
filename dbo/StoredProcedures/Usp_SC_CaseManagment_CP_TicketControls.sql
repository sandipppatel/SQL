
CREATE PROCEDURE [Usp_SC_CaseManagment_CP_TicketControls]  
  
-- =============================================            
-- Author:  Suchit Khunt            
-- Create date: 03-07-2024            
-- Description: Get controls for case managments            
-- EXEC Usp_SC_CaseManagment_CP_TicketControls 58,44,3          
-- EXEC Usp_SC_CaseManagment_CP_TicketControls 83,83,2  
-- EXEC Usp_SC_CaseManagment_CP_TicketControls 44,5,1,'General'  
------- HISTORY -------     
/*    
Name Date  Description     
----    
Suchit 10-07-24 @CaseManagementClientID added    
*/  
  
-- =============================================            
@EntityID AS INT = 0,  
@RequestTypeID AS INT = 0,  
@CaseManagementClientID AS INT = NULL,  
@CategoryText AS NVARCHAR(250) = NULL  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  
 DECLARE @CategoryId INT;  
  
 SELECT TOP 1 @CategoryId = CaseManagementTicketCategoryMasterID  
 FROM CaseManagementTicketCategoryMaster WITH(NOLOCK)  
 WHERE ClientID = @CaseManagementClientID AND CategoryName = @CategoryText;  
    
  SELECT  
   RTC.RequestTypeControlID  
     ,RTC.Label  
     ,RTC.Type AS Type  
     ,RTC.IsRequired  
     ,RTC.DefaultValue  
     ,RTC.DataKey  
     ,RTC.ControlValidationRuleID  
     ,RTC.Tooltip  
     ,RTC.MinLength  
     ,RTC.MaxLength  
     ,RTC.SortOrder  
     ,RTC.IsDisplay  
     ,RTC.IsRenderOnSingleRow  
     ,RTC.RequiredValidationMessage  
     ,MLData.value + ',' + CAST(MLData.MasterListID AS NVARCHAR(500)) AS DataKeyValue   
     ,CVR.Name AS ValidationRuleName  
     ,CVR.[Rule] AS ValidationRuleFormula  
     ,CVR.ErrorMessage AS ValidationRuleErrorMessage  
  FROM CaseManagementRequestTypeControl RTC WITH (NOLOCK)  
  LEFT JOIN CaseManagementRequestTypeTitle RTT WITH (NOLOCK)  
   ON RTC.RequestTypeTitleID = RTT.RequestTypeTitleID  
  LEFT JOIN CaseManagementRequestType RT WITH (NOLOCK)  
   ON RTT.RequestTypeID = RT.RequestTypeID  
  LEFT JOIN CaseManagementMasterList ML WITH (NOLOCK)  
   ON RT.EntityID = ML.MasterListID  
    AND ML.Name = 'Entity' AND ML.CaseManagementTicketCategoryMasterID = @CategoryId  
  LEFT JOIN CaseManagementMasterList MLData WITH (NOLOCK)  
   ON RTC.DataKey = MLData.Name AND MLData.CaseManagementTicketCategoryMasterID = @CategoryId  
    AND MLData.ClientID = @CaseManagementClientID  
  LEFT JOIN CaseManagementControlValidationRule CVR WITH (NOLOCK)  
   ON RTC.ControlValidationRuleID = CVR.ControlValidationRuleID  
  WHERE RT.EntityID = @EntityID  
  AND RT.RequestTypeID = @RequestTypeID  
  AND RTC.IsActive = 1  
  AND RTT.IsActive = 1  
  AND RT.IsActive = 1  
  AND ML.IsActive = 1  
  AND (MLData.IsActive = 1 OR MLData.IsActive IS NULL);  
  
 END TRY  
 BEGIN CATCH  
  IF @@trancount > 0  
   ROLLBACK TRANSACTION;  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO


CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_GetRequestTypeControlsBySection]        
-- ================================================================================================                  
-- Author  : Haresh Kyada                  
-- Created on :                   
-- Description : Get Request Type Controls By Section                  
-- Parameters : EXEC [Usp_SC_CaseManagement_GetRequestTypeControlsBySection] @TitleID=0             
                
-- Update History :-                
 -- Updated By: Hrishikesh Nangare                
 -- Updated On: 17/05/2024                 
 -- Description: added IF condition.        
 -- EXEC Usp_SC_CaseManagement_GetRequestTypeControlsBySection @CompanyID=1, @TitleID=1147, @ClientID=4, @IsRangamUser=1       
      
  -- Update History :-              
 -- Updated By: Hrishikesh Nangare              
 -- Updated On: 2/12/2024               
 -- Description: added parameter @CompanyID - For company wise ticketing system.        
-- =================================================================================================          
@CompanyID TINYINT=0,      
@TitleID INT,        
@IsRangamUser AS BIT = 0,        
@ClientID AS INT        
AS            
BEGIN            
    BEGIN TRY             
        SET NOCOUNT ON;          
             
        SELECT             
            CMRTC.*,            
            CMC.Name AS ClientName,        
            ISNULL(CMR.Name, '') AS ValidationRuleName,            
            ISNULL([CMR].[Rule], '') AS ValidationRuleFormula,            
            ISNULL(CMR.ErrorMessage, '') AS ValidationRuleErrorMessage,      
   CMRTT.Name AS RequestTypeTitle,     
   R.EntityID,  
   R.RequestTypeID,
   R.Name as RequestFor  
   ,d.Value as TicketFor
   ,cc.CategoryName 
        FROM CaseManagementRequestTypeControl CMRTC WITH(NOLOCK)             
        LEFT JOIN CaseManagementControlValidationRule CMR         
            ON CMRTC.ControlValidationRuleID = CMR.ControlValidationRuleID            
        LEFT JOIN CaseManagementClient CMC WITH(NOLOCK)         
            ON CMRTC.ClientID = CMC.ClientID        
		INNER JOIN CaseManagementRequestTypeTitle CMRTT WITH (NOLOCK)      
			ON CMRTC.RequestTypeTitleID = CMRTT.RequestTypeTitleID      
		INNER JOIN CaseManagementRequestType R WITH(NOLOCK)  
			ON R.RequestTypeID=CMRTT.RequestTypeID   
		INNER JOIN CaseManagementMasterList d WITH(NOLOCK)  
			ON d.MasterListID=R.EntityID
		INNER JOIN CaseManagementTicketCategoryMaster cc WITH(NOLOCK)  
			ON cc.CaseManagementTicketCategoryMasterID=d.CaseManagementTicketCategoryMasterID
        WHERE         
            (CMRTC.RequestTypeTitleID = @TitleID OR ((@TitleID = 0 OR @TitleID IS NULL) AND 1 = 1))            
            AND (   (@IsRangamUser = 1 AND @ClientID=0 AND 1 = 1)      
    OR(@IsRangamUser = 1 AND @ClientID>0 AND CMRTT.ClientID = @ClientID)      
    OR (@IsRangamUser = 0 AND CMRTT.ClientID = @ClientID))      
        ORDER BY         
            CMRTC.SortOrder,         
            CMRTC.[Label];        
             
    END TRY            
    BEGIN CATCH            
        EXEC uspErrorHandling;            
    END CATCH             
END;

GO


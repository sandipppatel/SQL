CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestTypeTitleByRequestType]      
-- ================================================================================================              
-- Author  : Haresh Kyada              
-- Created on :               
-- Description : Get Request Type Title By Request Type              
-- Parameters : 

/*
	EXEC [Usp_SC_CaseManagement_GetRequestTypeTitleByRequestType] 
	@CompanyID=1, 
	@RequestTypeID= 1180,
	@IsRangamUser=1,
	@ClientID=4
	
*/
            
-- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 17/05/2024             
 -- Description: added IF condition.           
    
 -- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 2/12/2024             
 -- Description: added parameter @CompanyID - For company wise ticketing system.     
 
 -- Update History :-            
 -- Updated By: Hrishikesh Nangare            
 -- Updated On: 25/03/2025            
 -- Description: added table CaseManagementMasterList in the join and EntityName in the select statement.
			-- added table CaseManagementTicketCategoryMaster in the join and CategoryName in the select statement.
-- =================================================================================================      
@CompanyID TINYINT=0,    
@RequestTypeID INT,    
@IsRangamUser AS BIT = 0,    
@ClientID AS INT    
AS        
BEGIN        
 BEGIN TRY         
     SET NOCOUNT ON;       
    
		SELECT         			
			crtt.*,      
			CMC.Name AS ClientName,
			cm.CategoryName AS CaseManagementTicketCategoryName,
			ml.Value AS EntityName,
			crt.Name AS RequestTypeName	
		FROM [CaseManagementRequestTypeTitle] crtt WITH(NOLOCK)      
		LEFT JOIN CaseManagementRequestType crt WITH(NOLOCK)      
			ON crtt.RequestTypeID = crt.RequestTypeID
		INNER JOIN CaseManagementMasterList ml
			ON ml.MasterListID = crt.EntityID
		INNER JOIN CaseManagementTicketCategoryMaster cm
			ON cm.CaseManagementTicketCategoryMasterID = ml.CaseManagementTicketCategoryMasterID
		LEFT JOIN CaseManagementClient CMC WITH(NOLOCK)     
			ON crtt.ClientID = CMC.ClientID     
     WHERE     
         (crtt.RequestTypeID = @RequestTypeID OR ((@RequestTypeID = 0 OR @RequestTypeID IS NULL) AND 1=1))        
         AND crtt.IsActive = 1        
        AND ((@IsRangamUser = 1 AND 1 = 1)    
			OR (@IsRangamUser = 0 AND CMC.ClientID = @ClientID))  
     ORDER BY     
         crtt.SortOrder,     
         crtt.Name;       
         
 END TRY        
 BEGIN CATCH          
     EXEC uspErrorHandling;        
 END CATCH         
END;

GO


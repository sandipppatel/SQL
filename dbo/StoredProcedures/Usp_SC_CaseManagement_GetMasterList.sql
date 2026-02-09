  
CREATE PROCEDURE [Usp_SC_CaseManagement_GetMasterList]   
-- ================================================================================================                        
-- Author  : Haresh Kyada                        
-- Created on :                         
-- Description : Get Master List                   
-- Parameters :   
 /*  
  EXEC [Usp_SC_CaseManagement_GetMasterList]   
  @CompanyID=1,  
  @ClientID=4,   
  @ID=0,  
  @For='Country',  
  @IsRangamUser=1   
 */                
                      
-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 27/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system 
 
 -- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 26/03/2025                    
 -- Description: Added CaseManagementTicketCategoryMaster table in join statement.
-- =================================================================================================     
@CompanyID TINYINT = 0,   
@ClientID INT,      
@ID INT = 0,      
@For VARCHAR(50) = '',      
@IsRangamUser AS BIT = 0      
AS      
BEGIN      
	BEGIN TRY      
		-- SET NOCOUNT ON added to prevent extra result sets from        
		-- interfering with SELECT statements.        
		SET NOCOUNT ON;      
      
		IF @For <> 'Company' AND @For <> 'Entity'      
		BEGIN      
			IF @ID = 0      
			BEGIN      
				SELECT *      
				FROM CaseManagementMasterList WITH (NOLOCK)      
				WHERE [Name] NOT IN ('Company', 'Entity')      
				AND  ((@IsRangamUser = 1 AND 1=1)      
				OR (@IsRangamUser=0 and ClientID = @ClientID) )     
				--AND (CaseManagementMasterList.CompanyID = @CompanyID)  
				ORDER BY SortOrder;      
			END      
			ELSE      
			BEGIN   
				SELECT      
					CMML.*,      
					CMC.Name AS ClientName      
					FROM CaseManagementMasterList CMML WITH (NOLOCK)      
					LEFT JOIN CaseManagementClient CMC WITH(NOLOCK) ON CMML.ClientID = CMC.ClientID        
				WHERE CMML.Name NOT IN ('Company', 'Entity')      
				AND CMML.MasterListID = @ID      
				AND  ((@IsRangamUser = 1 AND 1=1)      
				OR (@IsRangamUser=0 and CMML.ClientID = @ClientID) )   
				--AND (CMML.CompanyID = @CompanyID)  
				ORDER BY CMML.SortOrder;      
      
				SELECT *      
				FROM CaseManagementMasterListRequestTypeTxn      
				WHERE MasterListID = @ID;      
			END      
		END      
		ELSE      
		BEGIN     
			IF @ID = 0      
			BEGIN      
				SELECT      
					CMML.*,      
					CM.CategoryName AS CaseManagementTicketCategoryName ,
					CMC.Name AS ClientName    
				FROM CaseManagementMasterList CMML WITH (NOLOCK)    
				INNER JOIN CaseManagementTicketCategoryMaster CM
				ON CM.CaseManagementTicketCategoryMasterID = CMML.CaseManagementTicketCategoryMasterID
				LEFT JOIN CaseManagementClient CMC WITH(NOLOCK) ON CMML.ClientID = CMC.ClientID       
				WHERE CMML.Name = @For      
				AND  ((@IsRangamUser = 1 AND 1=1)      
				OR (@IsRangamUser=0 and CMML.ClientID = @ClientID) )   
				--AND CMML.CompanyID = @CompanyID  
				ORDER BY CMML.SortOrder;      
			END      
			ELSE      
			BEGIN      
				SELECT      
					CMML.*,      
					CMC.Name AS ClientName      
					FROM CaseManagementMasterList CMML WITH (NOLOCK)      
					LEFT JOIN CaseManagementClient CMC WITH(NOLOCK) ON CMML.ClientID = CMC.ClientID      
				WHERE MasterListID = @ID      
				AND (@IsRangamUser = 1      
				OR CMML.ClientID = @ClientID)   
				--AND CMML.CompanyID = @CompanyID  
				ORDER BY SortOrder;      
      
				SELECT *      
				FROM CaseManagementMasterListRequestTypeTxn      
				WHERE MasterListID = @ID;      
			END      
		END      
	END TRY      
	BEGIN CATCH      
		EXEC uspErrorHandling;      
	END CATCH      
END;

GO


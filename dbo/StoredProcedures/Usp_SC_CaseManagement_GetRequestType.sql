CREATE PROCEDURE [Usp_SC_CaseManagement_GetRequestType]       
-- =============================================          
-- Author  :  Haresh Kyada           
-- Create date :           
-- Description : Get Request Type          
-- Parameters : Exec [Usp_SC_CaseManagement_GetRequestType] @CompanyID=1, @ClientID=4, @RequestTypeID=0, @IsRangamUser=1   
  
-- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 29/11/2024                         
 -- Description: Added parameter @CompanyID - For company wise ticketing system     

 -- Update History :-                        
 -- Updated By: Hrishikesh Nangare                        
 -- Updated On: 25/03/2025                     
 -- Description: Comment parameter @CompanyID   
-- =============================================         
@CompanyID TINYINT = 0,        
@ClientID INT,          
@RequestTypeID INT = 0,    
@IsRangamUser AS BIT = 0      
AS          
BEGIN          
	BEGIN TRY          
		SET NOCOUNT ON;          
		DECLARE @entityID INT;          
		DECLARE @assignedTo VARCHAR(MAX);          
		DECLARE @roles VARCHAR(MAX);          
        
        SELECT @entityID = [CaseManagementRequestType].EntityID,          
               @roles = [CaseManagementRequestType].AccessByRoles,          
               @assignedTo = [CaseManagementRequestType].[AssignedTo]          
        FROM [CaseManagementRequestType]          
        WHERE CaseManagementRequestType.RequestTypeID = @RequestTypeID          
        AND (@IsRangamUser = 1 OR ClientID = @ClientID)    
		--AND (CompanyID = @CompanyID);  
                  
        DECLARE @table_users TABLE          
        ([Value] INT,          
         [Text]  VARCHAR(100)          
        );          
            
        INSERT INTO @table_users          
        EXEC [Usp_SC_CaseManagement_GetAssignedToList]          
             @ClientID,          
             @entityID,          
             @roles,          
             @assignedTo;          
                 
        DECLARE @assignedToName VARCHAR(MAX);          
        SET @assignedToName = '';          
        SELECT @assignedToName = @assignedToName+[Text]+', '          
        FROM @table_users;          
            
        DECLARE @assignedToID VARCHAR(MAX);          
        SET @assignedToID = '';          
        SELECT @assignedToID = @assignedToID+CAST([Value] AS VARCHAR)+', '          
        FROM @table_users;          
            
        DECLARE @table_roles TABLE          
        ([Value] INT,          
         [Text]  VARCHAR(100)          
        );          
            
        INSERT INTO @table_roles          
        EXEC [Usp_SC_CaseManagement_GetRoleList]          
             @ClientID,          
             @entityID;          
                 
        DELETE @table_roles          
        WHERE [Value] NOT IN          
        (          
            SELECT ID          
            FROM DBO.fnStringToIntArray(@roles)          
        );          
            
        DECLARE @roleName VARCHAR(MAX);          
        SET @roleName = '';          
        SELECT @roleName = @roleName+[Text]+', '          
        FROM @table_roles;          
            
        IF @RequestTypeID = 0          
        BEGIN          
            SELECT 
				cm.CategoryName AS CaseManagementTicketCategoryName,
				rt.RequestTypeID,          
                rt.EntityID,          
                rt.Name,          
                rt.IsActive,          
                rt.CreatedBy,          
                rt.CreatedOn,          
                rt.AccessByRoles,          
                rt.UpdatedBy,          
                rt.UpdatedOn,          
                rt.AssignedTo,          
                rt.ClientID,          
                m.[Value] AS EntityName,          
                @roles AS AccessByRolesName,          
                @assignedTo AS AssignedToName,    
				CMC.ClientID,  
				CMC.Name AS ClientName    
            FROM CaseManagementRequestType rt WITH(NOLOCK)          
            INNER JOIN CaseManagementMasterList m WITH(NOLOCK) ON rt.EntityID = m.MasterListID  
			INNER JOIN CaseManagementTicketCategoryMaster cm ON cm.CaseManagementTicketCategoryMasterID= m.CaseManagementTicketCategoryMasterID
			LEFT JOIN CaseManagementClient CMC WITH(NOLOCK) ON rt.ClientID = CMC.ClientID    
            WHERE (@IsRangamUser = 1 OR rt.ClientID = @ClientID)  
   --AND (rt.CompanyID = @CompanyID);          
        END;          
        ELSE          
        BEGIN          
            SELECT rt.RequestTypeID,          
                   rt.EntityID,          
                   rt.Name,          
                   rt.IsActive,          
                   rt.CreatedBy,          
                   rt.CreatedOn,          
                   rt.AccessByRoles,          
                   rt.UpdatedBy,          
     rt.UpdatedOn,          
                   @assignedToID as AssignedTo,          
                   rt.ClientID,          
                   m.[Value] AS EntityName,          
                   @roleName AS AccessByRolesName,          
                   @assignedToName AS AssignedToName          
            FROM CaseManagementRequestType rt WITH(NOLOCK)          
                 INNER JOIN CaseManagementMasterList m WITH(NOLOCK)   
     ON rt.EntityID = m.MasterListID          
            WHERE (@IsRangamUser = 1 OR rt.ClientID = @ClientID)          
                  AND rt.RequestTypeID = @RequestTypeID  
      --AND (rt.CompanyID = @CompanyID);          
        END;          
    END TRY          
    BEGIN CATCH          
        EXEC uspErrorHandling;          
    END CATCH;          
END;

GO


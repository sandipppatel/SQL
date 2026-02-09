
    
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAllRangamPointOfContact]             
              
-- =============================================              
-- Author  : Ravisha            
-- Create date : 2 Oct 2024             
-- Description : Get all Rangam Point of contacts for Support Provider              
-- EXEC command : EXEC Usp_SC_SupportProvider_GetAllRangamPointOfContact              
              
-- =============================================           
 @CompanyID int=1                 
AS              
BEGIN              
 BEGIN TRY    
  SET NOCOUNT ON;        
  SELECT DISTINCT   
   UM.UserID,   
   DisplayUserName,   
   UM.RoleID,    
   CASE   
    WHEN (UM.PositionGroupMasterID <> 0 OR UM.PositionGroupMasterID IS NOT NULL)   
      AND UM.RoleID IN (3, 4, 5)     
    THEN PGM.PositionGroupName   
    ELSE RM.RoleName   
   END AS RoleName,    
   UM.CompanyID,   
   CoM.IsActive,   
   0 AS ClientID,   
   RM.CompanyUserTypeID     
  FROM   
   UserMaster UM WITH (NOLOCK)     
  INNER JOIN   
   RoleMaster RM WITH (NOLOCK)     
   ON RM.RoleID = UM.RoleID    
  INNER JOIN   
   CompanyMaster CoM WITH (NOLOCK)   
   ON CoM.CompanyID = UM.CompanyID     
  LEFT OUTER JOIN   
   PositionGroupMaster PGM WITH (NOLOCK)   
   ON PGM.PositionGroupMasterID = UM.PositionGroupMasterID      
  WHERE   
   UM.RoleID NOT IN (1, 2)  
   AND RM.CompanyUserTypeID = 1
   AND CoM.IsActive = 1      
   AND UM.IsActive = 1    
  ORDER BY DisplayUserName ASC     
   
 END TRY                   
 BEGIN CATCH         
  EXEC dbo.Usperrorhandling;                   
 END CATCH;                   
END;

GO


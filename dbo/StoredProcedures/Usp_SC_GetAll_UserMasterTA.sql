CREATE PROCEDURE[Usp_SC_GetAll_UserMasterTA]    
-- =============================================    
-- Author    : Jaimin Patel    
-- Create date : 05-02-2025    
-- Description : Get All SA Record of dbo.UserMaster    
--Parameters : Exec [Usp_SC_GetAll_UserMasterTA]  
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
    
    SELECT UM.UserID,    
     UM.DisplayUserName,    
     COUNT(0) OVER() AS TotalCount    
    FROM UserMaster UM WITH (NOLOCK)    
    INNER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID = UM.RoleID    
    LEFT JOIN CompanyMaster CoM WITH (NOLOCK) ON com.CompanyID = UM.CompanyID    
    WHERE RM.CompanyUserTypeID = 1    
     AND UM.CompanyID = 1      
     AND ISNULL(UM.IsActive,0) = 1    
    ORDER BY DisplayUserName ASC    
    
  END TRY    
    BEGIN CATCH    
        EXEC dbo.Usperrorhandling;    
    END CATCH;    
END;

GO


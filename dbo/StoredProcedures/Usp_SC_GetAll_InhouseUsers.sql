


CREATE PROCEDURE [Usp_SC_GetAll_InhouseUsers]    
-- =============================================    
-- Author:  vishakha  
-- Create date: 08/11/2021  
-- Description: Get all rangam users
 -- Exec Usp_SC_GetAll_RangamUsers
-- =============================================    
AS    
BEGIN    
 SET NOCOUNT ON;      
 BEGIN TRY    
      
	select  
	UM.UserID,     
	DisplayUserName
	from UserMaster UM WITH (NOLOCK)       
	INNER JOIN RoleMaster RM WITH (NOLOCK)       
	ON RM.RoleID = UM.RoleID  
	WHERE
	RM.CompanyUserTypeID = 1         
	AND UM.IsActive = 1      
	ORDER BY DisplayUserName ASC
      
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
 END CATCH    
    
 SET NOCOUNT OFF;    
END

GO



CREATE VIEW [dbo].[vw_UserRoleInfo]  
AS  
SELECT UM.UserID,UM.RoleID,RM.CompanyUserTypeID FROM UserMaster UM WITH (NOLOCK)  
INNER JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID  
WHERE UM.ISACTIVE = 1

GO


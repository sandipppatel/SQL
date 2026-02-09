CREATE PROCEDURE [Beta_usp_Get_Requirement_AssignToUser]
/*
Author		:	Haresh
Created ON.	:	25-10-2017
Description :	Get Requirement Assign to User
Parameter	:	exec [Beta_usp_Get_Requirement_AssignToUser]				
*/
@CompanyID TINYINT=0
,@RoleID int =0
,@ClientAccountID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
;WITH TMPUSER AS (SELECT ROW_NUMBER()over(partition by um.userID order by UM.userID asc)RowNum,
  UM.UserID,UM.DisplayUserName,RM.RoleName,um.IsActive
			,(SELECT COUNT(RST.UserID)
				FROM RequirementAssignTxn rst  WITH(NOLOCK) WHERE RequirementAssignDate>= DATEADD(HOUR,-24,GETDATE()) AND  UserID=UM.UserID )AS LastDay 
			FROM UserMaster UM WITH(NOLOCK)
				INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
					ON uct.UserID=um.UserID
				INNER JOIN UserRoles UR WITH(NOLOCK)
					ON  UR.UserID=UM.UserID
				INNER JOIN RoleMaster RM WITH(NOLOCK) 
					ON  rm.RoleID=um.RoleID					
			WHERE um.isactive=1  
				AND uct.IsActive=1
				AND UR.RoleID IN (8,14,35,36,13)--Role In ( TL and TR)
				AND uct.CompanyID=@CompanyID
				AND ((@RoleID NOT IN (8,14,35,36,13) AND  1=1)
				OR (@RoleID IN (8,14,35,36,13) AND uct.ClientAccountTypeID=@ClientAccountID 
					AND 1=1)
				)
			)
		SELECT UserID,DisplayUserName,RoleName,IsActive,LastDay FROM TMPUSER WHERE RowNum=1
		ORDER BY DisplayUserName ASC		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


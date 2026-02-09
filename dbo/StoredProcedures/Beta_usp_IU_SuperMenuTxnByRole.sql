CREATE PROCEDURE [Beta_usp_IU_SuperMenuTxnByRole]
--================================================
-- Author		: Haresh Kyada
-- Created On	: 11/13/2018
-- Description	: [Beta_usp_IU_NotSubmitted]
--================================================
	
@RoleID      INT          = 0
,@SuperMenuTxn Beta_SuperMenuActionTxnType READONLY
AS
BEGIN
	BEGIN TRY
			
			DELETE FROM SuperMenuActionRoleTxn 
			WHERE SuperMenuActionTxnID	in (select SuperMenuActionTxnID FROM @SuperMenuTxn WHERE IsActive=0)

			DELETE FROM RolePermission WHERE RoleID=@RoleID
			AND PermissionID IN(
             SELECT PermissionID from SuperMenuTxn where SuperMenuActionTxnID 
			 IN(SELECT  SuperMenuActionTxnID from @SuperMenuTxn WHERE IsActive=0))

			 INSERT INTO SuperMenuActionRoleTxn(SuperMenuActionTxnID,RoleID)
			 SELECT SuperMenuActionTxnID,@RoleID FROM @SuperMenuTxn WHERE IsActive=1
			 and SuperMenuActionTxnID NOT IN (select SuperMenuActionTxnID FROM SuperMenuActionRoleTxn WITH(NOLOCK) WHERE RoleID=@RoleID)


			 INSERT INTO RolePermission(PermissionID,RoleID,CompanyID)
			 SELECT distinct ss.PermissionID,@RoleID,pm.CompanyID FROM SuperMenuTxn ss WITH(NOLOCK)
			 inner join Permission PM WITH(NOLOCK) ON PM.PermissionID=ss.PermissionID
			 WHERE SuperMenuActionTxnID IN(SELECT SuperMenuActionTxnID FROM @SuperMenuTxn WHERE IsActive=1 )
			 AND ss.PermissionID NOT IN (select PermissionID from RolePermission where RoleID=@RoleID)

    END TRY 
	BEGIN CATCH 
		EXEC uspErrorHandling;
		
	END CATCH;
END;

GO


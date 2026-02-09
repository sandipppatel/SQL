CREATE PROCEDURE [Beta_usp_IU_SuperMenuTxnByUser]
--================================================
-- Author		: Haresh Kyada
-- Created On	: 11/13/2018
-- Description	: [Beta_usp_IU_NotSubmitted]
--================================================
	
@UserID      INT          = 0
,@SuperMenuTxn Beta_SuperMenuActionTxnType READONLY
AS
BEGIN
	BEGIN TRY
			
			DELETE FROM SuperMenuActionUserTxn 
			WHERE SuperMenuActionTxnID	in (select SuperMenuActionTxnID FROM @SuperMenuTxn WHERE IsActive=0)

			DELETE FROM UserPermission WHERE UserID=@UserID
			AND PermissionID IN(
             SELECT PermissionID from SuperMenuTxn where SuperMenuActionTxnID 
			 IN(SELECT  SuperMenuActionTxnID from @SuperMenuTxn WHERE IsActive=0))

			 INSERT INTO SuperMenuActionUserTxn(SuperMenuActionTxnID,UserID)
			 SELECT SuperMenuActionTxnID,@UserID FROM @SuperMenuTxn WHERE IsActive=1
			 and SuperMenuActionTxnID NOT IN (select SuperMenuActionTxnID FROM SuperMenuActionUserTxn WITH(NOLOCK) WHERE UserID=@UserID)


			 INSERT INTO UserPermission(PermissionID,UserID,CompanyID)
			 SELECT distinct ss.PermissionID,@UserID,pm.CompanyID FROM SuperMenuTxn ss WITH(NOLOCK)
			 inner join Permission PM WITH(NOLOCK) ON PM.PermissionID=ss.PermissionID
			 WHERE SuperMenuActionTxnID IN(SELECT SuperMenuActionTxnID FROM @SuperMenuTxn WHERE IsActive=1 )
			 AND ss.PermissionID NOT IN (select PermissionID from UserPermission WITH(NOLOCK) where UserID=@UserID)

    END TRY 
	BEGIN CATCH 
		EXEC uspErrorHandling;
		
	END CATCH;
END;

GO


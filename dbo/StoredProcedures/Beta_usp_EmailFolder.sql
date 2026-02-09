CREATE PROCEDURE [Beta_usp_EmailFolder]

/*
Author		: Sweta Rana
Created On  : 25/12/2018
Description : Retrive the EmailFolder 
EXEC Beta_usp_EmailFolder 1,7,7
*/

@CompanyID   TINYINT = 1,
@FromEmailID INT     = 0,
@UserID      INT     = 0
AS
     BEGIN
         BEGIN TRY
	     
	    IF EXISTS(Select 1 From UserRoles WITH(NOLOCK) WHERE UserID = @UserID and RoleID in (1,5,17))
	     BEGIN
                     SELECT FM.EmailFolderID,
                            EmailFolderName,
                            DisplayOrderOnScreen
                     FROM EmailFolderMaster FM WITH (NOLOCK)
                     WHERE DisplayOrderOnScreen <= 7
                           OR FM.EmailFolderID IN(4, 16, 21, 25, 51, 52, 53, 55)
                     AND FM.CompanyID = 1
                     GROUP BY FM.EmailFolderID,
                              EmailFolderName,
                              DisplayOrderOnScreen
                     ORDER BY DisplayOrderOnScreen ASC;
                 END;
		  ELSE IF EXISTS
             (
                 SELECT 1
                 FROM [dbo].[Permission]
                 WHERE PermissionID IN
                 (
                 (
                     SELECT PermissionID
                     FROM [dbo].[RolePermission] WITH (NOLOCK)
                     WHERE RoleID IN
                     (
                         SELECT RoleID
                         FROM UserRoles
                         WHERE UserID = @UserID
                     )
                     UNION
                     SELECT PermissionID
                     FROM UserPermission
                     WHERE UserID = @UserID
                 )
                 )
                       AND PermissionDescription = 'Communication-IsRangamCares'
             )
                 BEGIN
                     SELECT FM.EmailFolderID,
                            EmailFolderName,
                            DisplayOrderOnScreen
                     FROM EmailFolderMaster FM WITH (NOLOCK)
                     WHERE DisplayOrderOnScreen <= 7
                           OR FM.EmailFolderID IN(4, 16, 21, 25, 51, 52, 53)
                     AND FM.CompanyID = 1
                     GROUP BY FM.EmailFolderID,
                              EmailFolderName,
                              DisplayOrderOnScreen
                     ORDER BY DisplayOrderOnScreen ASC;
                 END;
             ELSE
                 BEGIN
                     SELECT FM.EmailFolderID,
                            EmailFolderName,
                            DisplayOrderOnScreen
                     FROM EmailFolderMaster FM WITH (NOLOCK)
                     WHERE DisplayOrderOnScreen <= 7
                           OR FM.EmailFolderID IN(4, 16, 21, 25, 51, 53)
                     AND FM.CompanyID = 1
                     GROUP BY FM.EmailFolderID,
                              EmailFolderName,
                              DisplayOrderOnScreen
                     ORDER BY DisplayOrderOnScreen ASC;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


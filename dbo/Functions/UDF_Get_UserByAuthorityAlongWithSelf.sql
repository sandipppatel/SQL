CREATE FUNCTION [dbo].[UDF_Get_UserByAuthorityAlongWithSelf](
    @MANAGERID INT = 0
)
RETURNS TABLE
AS
     RETURN(
     WITH q
          AS (
          SELECT USERID,
                 ParentUserID
          FROM UserReportAuthority WITH (NOLOCK)
          WHERE UserID = @MANAGERID 
			
          UNION ALL

          SELECT m.USERID,
                 m.ParentUserID
          FROM UserReportAuthority m WITH (NOLOCK)
               JOIN q ON m.ParentUserID = q.UserID)

          SELECT DISTINCT
                 q.UserID,
                 um.DisplayUserName [UserName],
                 um.UserEmail [UserEmail],
                 q.ParentUserID AS AdminID,
                 UM.RoleId,
                 rep.DisplayUserName [AdminName],
                 rep.UserEmail [AdminEmail]
			  --,
     --            CASE
     --                WHEN PMUTRole.RoleId IS NULL
     --                     AND PMUT.RoleId IS NOT NULL
     --                THEN PMUT.RoleId
     --                ELSE PMUTRole.RoleId
     --            END PMRoleID,
     --            CASE
     --                WHEN PMUTRole.RoleId IS NULL
     --                     AND PMUT.RoleId IS NOT NULL
     --                THEN rep.FirstName+' '+rep.Lastname
     --                ELSE PM.FirstName+' '+PM.Lastname
     --            END [PMName],
     --            CASE
     --                WHEN PMUTRole.RoleId IS NULL
     --                     AND PMUT.RoleId IS NOT NULL
     --                THEN rep.Email
     --                ELSE PM.Email
     --            END [PMEmail]
          FROM q
               INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = q.UserID
               INNER JOIN UserMaster rep WITH (NOLOCK) ON rep.UserID = q.ParentUserID
          );

GO


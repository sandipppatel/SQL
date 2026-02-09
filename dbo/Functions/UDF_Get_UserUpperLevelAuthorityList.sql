CREATE FUNCTION [dbo].[UDF_Get_UserUpperLevelAuthorityList](
    @UserID INT = 0
)
RETURNS TABLE
AS
     RETURN(
      WITH q
          AS (
          SELECT USERID,
                 ParentUserID
          FROM UserReportAuthority WITH (NOLOCK)
          WHERE UserID = @UserID
			
          UNION ALL

          SELECT m.USERID,
                 m.ParentUserID
          FROM UserReportAuthority m WITH (NOLOCK)
               JOIN q ON q.ParentUserID = m.UserID)

          SELECT DISTINCT
                 q.UserID,
                 um.DisplayUserName [UserName],
                 um.UserEmail [UserEmail],
                 q.ParentUserID AS AdminID,
                 UM.RoleId,
                 rep.DisplayUserName [AdminName],
                 rep.UserEmail [AdminEmail]
          FROM q
               INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = q.UserID
               INNER JOIN UserMaster rep WITH (NOLOCK) ON rep.UserID = q.ParentUserID
          );

GO


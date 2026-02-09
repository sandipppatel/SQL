CREATE FUNCTION [dbo].[UDF_Get_UserByAuthority](@MANAGERID INT = 0)
RETURNS TABLE
AS
     RETURN(
     WITH q
          AS (
          SELECT USERID,
                 ParentUserID REPORTINGID
          FROM UserReportAuthority WITH (NOLOCK)
          WHERE UserID = @MANAGERID-- this condition defines the ultimate ancestors in your chain, change it as appropriate
			
          UNION ALL
          SELECT m.USERID,
                 m.ParentUserID AS REPORTINGID
          FROM UserReportAuthority m WITH (NOLOCK)
               JOIN q ON m.ParentUserID = q.UserID)

          SELECT DISTINCT
                 q.UserID,
                 um.DisplayUserName [UserName],
                 um.UserEmail [UserEmail],
                 q.ReportingID AS AdminID,
                 rep.DisplayUserName [AdminName],
                 rep.UserEmail [AdminEmail] 
          FROM q
               INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = q.UserID
               INNER JOIN UserReportAuthority UT WITH (NOLOCK) ON UT.UserId = UM.UserID
               LEFT JOIN UserMaster rep WITH (NOLOCK) ON rep.UserID = q.ReportingID
               LEFT JOIN UserReportAuthority PMUT WITH (NOLOCK) ON PMUT.UserId = rep.UserId
            WHERE q.UserID != @MANAGERID
		)

GO


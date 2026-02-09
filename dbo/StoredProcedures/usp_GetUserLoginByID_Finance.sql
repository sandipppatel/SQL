CREATE PROCEDURE [usp_GetUserLoginByID_Finance]
-- =============================================
-- Author:		Shailesh Desai
-- Create date: 17-March-2023
-- Description:get GetUserLogin by Id to genrate UserID Finance
-- Parameters	:	Exec [usp_GetUserLoginByID_Finance] 
-- =============================================
-- Add the parameters for the stored procedure here	
@UserID    INT           = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             
                     SELECT @UserID = UM.UserID
                     FROM UserMaster Um WITH (nolock)
                          INNER JOIN UserCompanyTxn UCT WITH (nolock) ON uct.UserID = um.UserID
                     WHERE UM.IsActive = 1
                           AND uct.IsActive = 1
                           AND UCT.IsDefaultLogin = 1
                           AND um.UserID = @UserID
                           --AND um.[Password] = @Password;
                     IF(@userID <> 0)
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM UserAttendance
                                 WHERE UserID = @userId
                                       AND DATEDIFF(d, intime, GETDATE()) = 0
                             )
                                 BEGIN
                                     INSERT INTO UserAttendance
                                     (UserID,
                                      InTime,
                                      Outtime
                                     )
                                     VALUES
                                     (@UserID,
                                      GETDATE(),
                                      NULL
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE UserAttendance
                                       SET
                                           OutTime = NULL
                                     WHERE UserID = @userID
                                           AND DATEDIFF(d, intime, GETDATE()) = 0;
                                 END;
                             IF EXISTS
                             (
                                 SELECT 1
                                 FROM UserBreakTime
                                 WHERE UserID = @userId
                                       AND InTime IS NULL
                                       AND DATEDIFF(d, OutTime, GETDATE()) = 0
                             )
                                 BEGIN
                                     UPDATE UserBreakTime
                                       SET
                                           InTime = GETDATE()
                                     WHERE UserID = @userId
                                           AND InTime IS NULL
                                           AND DATEDIFF(d, OutTime, GETDATE()) = 0;
                                 END;
                         END;
                     SELECT TOP 1 um.UserID,
                                  um.CompanyID,
                                  um.UserEmail,
                                  um.Password,
                                  LM.LocationName AS OfficeLocation			   ,
                                  --,um.RoleID

                                  CASE
                                      WHEN um.RoleID = 23
                                      THEN 8
                                      ELSE um.RoleID
                                  END AS RoleID,
                                  um.IsActive,
                                  um.IsRemote,
                                  um.IsCallScriptEnabled,
                                  um.DisplayUserName,
                                  RM.RoleName,
                                  um.Extension,
                                  um.CellPhone,
                                  UserAPI.Monster,
                                  UserAPI.CareerBuilder,
                                  ISNULL(
                                        (
                                            SELECT uct.UserCompanyTxnID,
                                                   uct.UserID,
                                                   uct.ClientAccountTypeID,
                                                   uct.FromEmailID,
                                                   uct.IsActive,
                                                   uct.IsDefaultLogin,
                                                   ISNULL(
                                                         (
                                                             SELECT TOP 1 c.FromEmailID,
                                                                          c.Email,
                                                                          c.UserName,
                                                                          c.Password,
                                                                          c.CompanyServerID,
                                                                          c.IsActive,
                                                                          c.UserID,
                                                                          c.ClientAccountTypeID,
                                                                          ISNULL(
                                                                                (
                                                                                    SELECT TOP 1 csm.CompanyServerID,
                                                                                                 csm.ServerName,
                                                                                                 csm.Port,
                                                                                                 csm.IsSMTPOrPOP3,
                                                                                                 csm.IsSSLRequired,
                                                                                                 csm.IsActive,
                                                                                                 csm.CompanyID
                                                                                    FROM CompanyServerMaster csm WITH (nolock)
                                                                                    WHERE csm.CompanyServerID = c.CompanyServerID
                                                                                    FOR XML PATH('CompanyServerMaster'), TYPE
                                                                                ), '')
                                                             FROM FromEmailMaster c WITH (nolock)
                                                             WHERE c.FromEmailID = uct.FromEmailID
                                                             FOR XML PATH('FromEmailMaster'), TYPE
                                                         ), ''),
                                                   ISNULL(
                                                         (
                                                             SELECT cat.ClientAccountTypeID,
                                                                    cat.Perfix,
                                                                    cat.ClientAccountName
                                                             FROM ClientAccountType cat WITH (nolock)
                                                             WHERE cat.ClientAccountTypeID = uct.ClientAccountTypeID
                                                             FOR XML PATH('ClientAccountType'), TYPE
                                                         ), '')
                                            FROM UserCompanyTxn uct WITH (nolock)
                                            WHERE uct.UserID = um.UserID
                                            FOR XML PATH('UserCompanyTxn'), TYPE
                                        ), '') AS 'UserCompanyTxns',
                                  IsSurveySubmit = 1,
                                  IsRangamCaresUser = (CASE
                                                           WHEN um.RoleID = 23
                                                           THEN 1
                                                           ELSE 0
                                                       END)
                                  -- ISNULL((Select TOP 1 1 From UserRepliedWith URW WITH(NOLOCK)
                                  --	INNER JOIN UserMaster ums with(nolock) on ums.UserID=URW.UserID
                                  --WHERE ums.UserEmail= @UserEmail  AND ReviewPeriodID = 5),0)
			
                     FROM UserMaster um WITH (NOLOCK)
                          INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID = um.RoleID
                          LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
                          LEFT JOIN
                     (
                         SELECT uai.userID,
                                CONVERT( BIT, MIN(CASE
                                                      WHEN ApiPortalID = 1
                                                      THEN CONVERT(INT, IsAccess)
                                                  END)) Monster,
                                CONVERT( BIT, MIN(CASE
                                                      WHEN ApiPortalID = 2
                                                      THEN CONVERT(INT, IsAccess)
                                                  END)) CareerBuilder
                         FROM UserApiAccess UAI WITH (nolock)
                              INNER JOIN UserMaster um WITH (nolock) ON uai.UserID = um.UserID
                         WHERE um.UserID = @UserID
                               --AND um.Password = @Password
                         GROUP BY uai.UserID
                     ) UserAPI ON UserAPI.UserID = um.UserID
                     WHERE um.UserID = @UserID
                           --AND um.Password = @Password
                           AND um.IsActive = 1
                     FOR XML PATH('UserLogin');                
             
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO


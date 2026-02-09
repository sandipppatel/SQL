
CREATE PROCEDURE[Usp_SC_GetUserLogin]
-- =============================================
-- Author:		nikita
-- Create date: 23-09-2015
-- Description:get GetUserLogin by Id to genrate UserEmail
-- Parameters	:	Exec [Usp_SC_GetUserLogin] 'paul@vulcan.com','whCgIfr+40Q='
-- =============================================
-- Add the parameters for the stored procedure here	
@UserEmail NVARCHAR(255) = NULL,
--@Password  NVARCHAR(100) = NULL,
@UserID    INT           = 0,
@Flag      INT           = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             IF(@Flag = 0)
                 BEGIN
                     --declare @UserID int =0

                     SELECT @UserID = UM.UserID
                     FROM UserMaster Um WITH (nolock)
                          LEFT JOIN UserCompanyTxn UCT WITH (nolock) ON uct.UserID = um.UserID
                     WHERE UM.IsActive = 1
                           AND um.UserEmail = @UserEmail
                           --AND um.[Password] = @Password;
                     IF(@userID <> 0)
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM UserAttendance WITH (nolock)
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
                                 FROM UserBreakTime WITH (nolock)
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
                     SELECT um.UserID,
                            um.CompanyID,
                            um.IsTwoStepEnable,
                            ClientAccountTypeID = um.CompanyID,
                            um.UserEmail,
                            um.Password,
                            LM.LocationName AS OfficeLocation,
                            --,RoleID= case when um.CompanyID=1 and um.RoleID=3 then 1 else um.RoleID end

                            --CASE
                            --    WHEN um.CompanyID = 1
                            --         AND um.RoleID = 3
                            --    THEN 1                               
                            --    ELSE um.RoleID
                            --END AS RoleID,
							um.RoleID AS RoleID,
                            CASE
                                --WHEN um.RoleID = 7 --Changed by Nevish for Role based access
                                WHEN RM.CompanyUserTypeID = 2
                                THEN Client.IsActive
                                ELSE um.IsActive
                            END AS IsActive,
                            RemoteAccess = um.IsRemote,
                            um.IsCallScriptEnabled,
                            um.DisplayUserName,
                            RM.RoleName,
                            um.Extension,
                            um.CellPhone,
                            um.WorkPhone,
                            CASE
                                WHEN CUT.ClientID IS NOT NULL
                                THEN client.ClientName
                                ELSE com.CompanyName
                            END AS CompanyName,
                            uct.UserCompanyTxnID,
                            UserCompanyIsActive = CASE
                                                      --WHEN um.RoleID = 7 --Changed by Nevish for Role based access
                                                      WHEN RM.CompanyUserTypeID = 2
                                                           AND ISNULL(
                                                                     (
                                                                         SELECT TOP 1 CST.ClientStatusMasterId
                                                                         FROM ClientStatusTxn CST WITH (NOLOCK)
                                                                         WHERE CST.ClientID = Client.ClientID
                                                                         ORDER BY 1 DESC
                                                                     ), 0) <> 2
                                                      THEN 0
													  --WHEN um.RoleID in (3,4,5) AND um.CompanyID > 1 AND com.IsActive <> 1 --Changed by Nevish for Role based access
													  WHEN (RM.CompanyUserTypeID = 3 OR RM.CompanyUserTypeID = 4) AND com.IsActive <> 1
													  THEN 0
                                                      ELSE um.IsActive
                                                  END,
                            uct.IsDefaultLogin,
                            ISNULL(FEM.FromEmailID, 1) AS FromEmailID,
                            FromEmail = FEM.Email,
                            SMTPUserName = FEM.UserName,
                            SMTPPassword = FEM.Password,
                            csm.CompanyServerID,
                            SMTPServerName = csm.ServerName,
                            SMTPPort = csm.Port,
                            csm.IsSMTPOrPOP3,
                            csm.IsSSLRequired,
                            AM.Address1,
                            ZM.ZIPCode,
                            cm.CityName,
                            sm.StateName,
                            sm.StateShortName,
                            cct.OfficeNumber,
                            cct.Fax,
                            Cw.CompanyWebsiteText,
                            com.ServiceOfferID,
                            CUT.ClientID,
                            CASE
                                WHEN EXISTS
                     (
                         SELECT 1
                         FROM ClientLogoTxn WITH (NOLOCK)
                         WHERE ClientID = CUT.ClientID
                               AND IsActive = 1
                     )
                                THEN 1
                                ELSE 0
                            END AS HasLogo,
                     (
                         SELECT LogoImage
                         FROM ClientLogoTxn WITH (NOLOCK)
                         WHERE ClientID = CUT.ClientID
                               AND IsActive = 1
                     ) AS LogoImage,
                     (
                         SELECT LogoType
                         FROM ClientLogoTxn WITH (NOLOCK)
                         WHERE ClientID = CUT.ClientID
                               AND IsActive = 1
                     ) AS LogoType,
                     (
                         SELECT LogoName
                         FROM ClientLogoTxn WITH (NOLOCK)
                         WHERE ClientID = CUT.ClientID
                               AND IsActive = 1
                     ) AS LogoName,
                            ISNULL(JSComp.JobScrapingCompanyID, 0) AS JobScrapingCompanyID, 
                        com.CompanyTypeID,
						RM.CompanyUserTypeID
						,um.PasswordHashEncoded
						,um.Salt
                     FROM UserMaster um WITH (NOLOCK)
                          INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID = um.RoleID
                          LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
                          LEFT JOIN UserCompanyTxn uct WITH (nolock) ON uct.UserID = um.UserID
                          LEFT JOIN FromEmailMaster FEM WITH (nolock) ON FEM.FromEmailID = uct.FromEmailID
                                                                         AND fem.IsActive = 1
                          LEFT JOIN CompanyServerMaster csm WITH (nolock) ON csm.CompanyServerID = FEM.CompanyServerID
                                                                             AND csm.IsActive = 1
                          LEFT JOIN CompanyMaster com WITH (NOLOCK) ON com.CompanyID = um.CompanyID
                          LEFT JOIN CompanyWebsite CW WITH (NOLOCK) ON CW.CompanyID = um.CompanyID
                          LEFT JOIN
                     (
                         SELECT AddressID,
                                OfficeNumber,
                                Fax,
                                CompanyID
                         FROM CompanyContactTxn
                         WHERE CompanyContactTxnID IN
                         (
                             SELECT MIN(CompanyContactTxnID)
                             FROM CompanyContactTxn
                             GROUP BY CompanyID
                         )
                     ) CCT ON CCT.CompanyID = com.CompanyID
                          LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCT.AddressID
                          LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = am.ZIPCodeID
                          LEFT JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZM.CityID
                          LEFT JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
                          LEFT JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID = um.UserID
                          LEFT JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = CUT.ClientID AND Client.IsActive = 1
                          LEFT JOIN 
					 (SELECT TOP 1 JSC.JobScrapingCompanyID, CMSC.ClientID 
					 FROM ClientMaptoScrapingCompany CMSC WITH (NOLOCK)
					 INNER JOIN ClientMaster CM1 WITH(NOLOCK) ON CMSC.ClientID = CM1.ClientID
                          INNER JOIN JobScrapingCompany JSC WITH (NOLOCK) ON JSC.Company = CM1.ClientName)
					 JSComp ON JSComp.ClientID = Client.ClientID
                     WHERE um.UserEmail = @UserEmail
                          -- AND um.Password = @Password;
                           --AND com.IsActive = 1; // Created UserCompanyIsActive
                 END;
             ELSE
             IF(@Flag = 1)
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM UserAttendance WITH (nolock)
                         WHERE UserID = @userId
                               AND DATEDIFF(d, intime, GETDATE()) = 0
                     )
                         BEGIN
                             UPDATE UserAttendance
                               SET
                                   OutTime = GETDATE()
                             WHERE UserID = @userId
                                   AND DATEDIFF(d, intime, GETDATE()) = 0;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO


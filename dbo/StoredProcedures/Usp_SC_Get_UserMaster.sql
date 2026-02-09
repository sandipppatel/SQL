  
CREATE PROCEDURE [Usp_SC_Get_UserMaster]  
-- =============================================  
-- Created By : Nikita Shah  
-- Create date : 27-01-2016  
-- Description : UserMaster for individual UserID  
-- Parameters : Exec [Usp_Get_UserMaster]  @UserID=7723  
-- Updated By : Sandip Patel (Get Location based on UserID)  
--Shailesh Desai(Get StartDate & EndDate based on UserID from RemoteUserLogin)  
--Shailesh Desai(14-10-2016 - Get User Cell Phone)  
--Anthony Mallgren (08-03-2021 - Set all UserEmailLocationNotification to IsActive = 0)  
-- Vaibhavi Raval on 10-05-2021 - Get user delegate info and will return two tables : one for getting active delegate info and another for it's history  
--          and added columns to get delegate details on userdetails screen  
/*  
History--  
----------------  
Author  Date   Description  
Suchit  22-11-2022  Resolve - Ambiguous column name 'IsActive'.  
*/  
-- =============================================  
@UserID INT          = 0,  
@Email  VARCHAR(255) = NULL  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
    
  
             -- If "No emails" (3) is selected, deactivate all UserEmailLocationNotification records, to prevent unwanted emails.  
             DECLARE @JobEmailNotificationTypeID INT;  
             SELECT @JobEmailNotificationTypeID = ujns.JobEmailNotificationTypeID  
             FROM UserJobsNotificationSettings ujns WITH (NOLOCK)  
             WHERE ujns.UserID = @UserID;  
             IF @JobEmailNotificationTypeID = 3  
                 BEGIN  
                     UPDATE UserEmailLocationNotification  
                       SET  
                           IsActive = 0  
                     WHERE UserID = @UserID;  
                 END;  
             SELECT DISTINCT  
                    um.UserID,  
                    um.UserEmail,  
                    um.Password,  
                    um.LocationID     , ----LM.LocationName  
                    um.RoleID,  
                    um.IsActive,  
                    um.IsTwoStepEnable,  
                    um.IsRemote,  
                    um.DisplayUserName,  
                    um.WorkPhone,  
                    um.Extension,  
                    um.CompanyID,  
                    um.IsCallScriptEnabled,  
             (  
                 SELECT TOP 1 IsEligible  
                 FROM UserIncentive WITH(NOLOCK)  
                 WHERE UserID = um.UserID  
                 ORDER BY EffectiveDate DESC  
             ) AS IsEligibleForIncentive,  
             (  
                 SELECT TOP 1 UserActiveFromID  
                 FROM UserActiveFrom WITH(NOLOCK)  
                 WHERE UserID = um.UserID  
                 ORDER BY UserActiveFromDate DESC  
             ) AS UserActiveFromID,  
                      
                          (  
                              SELECT TOP 1 ISNULL(ParentUserID,0)  
                              FROM UserReportAuthority WITH(NOLOCK)  
                              WHERE UserID = um.UserID  
                          ) AS ReportTo,  
                    CONVERT(     VARCHAR(10), RemoteUserLogin.StartDate, 101) AS StartDate,  
                    CONVERT(     VARCHAR(10), RemoteUserLogin.EndDate, 101) AS EndDate,  
                    um.CellPhone,  
                    StateAlerts = STUFF(  
                                       (  
                                           SELECT ','+CONVERT( VARCHAR, StateID)  
                                           FROM UserAlerts WITH(NOLOCK)  
                                           WHERE UserID = UM.UserID  
                                           FOR XML PATH('')  
                                       ), 1, 1, ''),  
                    um.CityID,  
                    um.StateID,  
                    SM.CountryID,  
                    CASE  
                        WHEN CUT.ClientID IS NOT NULL  
                        THEN client.ClientName  
                        ELSE cm.CompanyName  
                    END AS CompanyName,  
     CUT.ClientID,  
                    um.LinkedInProfile,  
                    um.PositionGroupMasterID,  
                    PGM.PositionGroupName,  
                    USNS.AssignJobsTypeMasterID,  
                    USNS.JobEmailNotificationTypeID,  
                    AJTM.AssignJobsType,  
                    JENT.NotificationType,  
                    ISNULL(CMM.CommunityMemberID, 0) AS CommunityMemberID,  
                    ISNULL(Client.IsTwoStepEnableForUser, 0) AS IsTwoStepEnableForUser,  
                    um.JobTitleID,  
                    jtm.JobTitleText,  
             (  
                 SELECT STUFF(  
                             (  
                                 SELECT ', '+[LocationName]  
                                 FROM  
                                 (  
                                     SELECT cm.CountryName [LocationName]  
                                     FROM UserEmailLocationNotification ueln WITH (NOLOCK)  
                                          JOIN CountryMaster cm WITH (NOLOCK) ON ueln.CountryID = cm.CountryID  
                                     WHERE StateID IS NULL  
                                           AND UserID = @UserID  
                                           AND ueln.IsActive = 1  
                                     UNION  
                                     SELECT sm.StateName [LocationName]  
                                     FROM UserEmailLocationNotification ueln WITH (NOLOCK)  
                                          JOIN StateMaster sm WITH (NOLOCK) ON ueln.StateID = sm.StateID  
                                     WHERE UserID = @UserID  
                                           AND ueln.IsActive = 1  
                                 ) x  
                                 FOR XML PATH('')  
                             ), 1, 2, '')  
             ) AS SelectedUserEmailNotificationLocations,  
                    CASE  
                        WHEN DUDT.ISActive = 1  
                        THEN DTUM.DisplayUserName  
                        ELSE ''  
                    END AS DelegateUserName,  
                    CASE  
                        WHEN TDUT.IsDelegateAssign = 2  
                             AND DUDT.ISActive = 1  
                        THEN DUDT.StartDate  
                        ELSE NULL  
                    END AS DelegateStartDate,  
                    CASE  
                        WHEN TDUT.IsDelegateAssign = 2  
                             AND DUDT.ISActive = 1  
                        THEN DUDT.EndDate  
                        ELSE NULL  
                    END AS DelegateEndDate,  
                    CASE  
                        WHEN DUDT.ISActive = 1  
                        THEN TDUT.IsDelegateAssign  
                        ELSE 0  
                    END AS IsDelegateAssign,  
                    ISNULL(  
                          (  
                              SELECT TOP 1 UEmail.UserEmail  
                              FROM UserReportAuthority URA WITH (NOLOCK)  
                                   INNER JOIN Usermaster UEmail WITH (NOLOCK) ON UEmail.UserID = URA.ParentUserID  
                              WHERE URA.UserID = um.UserID  
                          ), NULL) AS ReportToEmail,  
                    ISNULL(  
                          (  
                              SELECT TOP 1 UPhone.WorkPhone  
                              FROM UserReportAuthority URA WITH (NOLOCK)  
                                   INNER JOIN Usermaster UPhone WITH (NOLOCK) ON UPhone.UserID = URA.ParentUserID  
                              WHERE URA.UserID = um.UserID  
                          ), NULL) AS ReportToWorkPhone,  
                    ISNULL(  
                          (  
                              SELECT TOP 1 UExt.Extension  
                              FROM UserReportAuthority URA WITH (NOLOCK)  
                                   INNER JOIN Usermaster UExt WITH (NOLOCK) ON UExt.UserID = URA.ParentUserID  
       WHERE URA.UserID = um.UserID  
                          ), NULL) AS ReportToExt,  
                    CASE  
                        WHEN DUDT.ISActive = 1  
                        THEN TDUT.DelegateUserID  
                        ELSE 0  
                    END AS DelegateUserID,  
                    CASE  
                        WHEN DUDT.ISActive = 1  
                        THEN DTUM.UserEmail  
                        ELSE NULL  
                    END AS DelegateUserEmail,  
                    CASE  
                        WHEN DUDT.ISActive = 1  
                        THEN DTUM.WorkPhone  
                        ELSE NULL  
                    END AS DelegateUserNumber,  
                    DUDT.ISActive AS IsActiveDelegate 
					 ,CPT.ValueText AS SourcingMethod      
             FROM UserMaster um WITH (NOLOCK)  
                  LEFT OUTER JOIN RemoteUserLogin WITH (NOLOCK) ON um.UserID = RemoteUserLogin.UserID  
                  INNER JOIN CompanyMaster cm WITH (NOLOCK) ON cm.CompanyID = um.CompanyID  
				  
                  LEFT OUTER JOIN JobTitleMaster jtm WITH (NOLOCK) ON um.JobTitleID = jtm.JobTitleID  
                  LEFT JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID = um.UserID  
                  LEFT JOIN ClientMaster Client WITH (NOLOCK) ON Client.ClientID = CUT.ClientID  
                  LEFT OUTER JOIN PositionGroupMaster PGM WITH (NOLOCK) ON PGM.PositionGroupMasterID = UM.PositionGroupMasterID  
                  LEFT JOIN UserJobsNotificationSettings USNS WITH (NOLOCK) ON USNS.UserID = UM.UserID  
                  LEFT JOIN AssignJobsTypeMaster AJTM WITH (NOLOCK) ON AJTM.AssignJobsTypeMasterID = USNS.AssignJobsTypeMasterID  
                  LEFT JOIN JobEmailNotificationType JENT WITH (NOLOCK) ON JENT.JobEmailNotificationTypeID = USNS.JobEmailNotificationTypeID  
                  LEFT JOIN CommunityMemberMaster CMM WITH (NOLOCK) ON CMM.Email = um.UserEmail  
                  LEFT JOIN StateMaster SM WITH (NOLOCK) ON um.StateID = SM.StateID  
                  LEFT JOIN TimesheetDelegateUserTxn TDUT WITH (NOLOCK) ON TDUT.UserID = UM.UserID  
                  LEFT JOIN UserMaster DTUM WITH (NOLOCK) ON DTUM.UserID = TDUT.DelegateUserID  
                  LEFT JOIN DelegateUserDateTxn DUDT WITH (NOLOCK) ON DUDT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID  
                                                                      AND DUDT.ISActive = 1  
																	  LEFT JOIN ClientPreferenceTxn CPT WITH(NOLOCK)  ON CPT.ClientID = Client.ClientID AND CPT.KeyText='SourcingMethod' 
             --LEFT OUTER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationId = UM.LocationID  
             WHERE um.UserID = @UserID  
                   OR (um.UserEmail = @Email  
                       AND um.IsActive = 1);  
  
             --Select UserSignatureID  
             --  ,UserSignatureTitle  
             --  ,UserSignatureDescription  
             --  ,IsDefaultSelection  
             --  ,UserID  
             -- from UserSignature where UserID = @UserID  
  
  
             SELECT UCT.UserCompanyTxnID,  
                    UCT.UserID      ,  
                    -- ,UCT.ClientAccountTypeID  
                    UCT.FromEmailID,  
                    UCT.IsActive,  
                    UCT.IsDefaultLogin  
             --,CAT.ClientAccountName  
             FROM UserCompanyTxn UCT WITH(NOLOCK)  
             --INNER JOIN ClientAccountType CAT WITH (NOLOCK) on CAT.ClientAccountTypeID=UCT.ClientAccountTypeID  
             WHERE UserID = @UserID;  
             SELECT UELN.UserEmailLocationNotificationID,  
                    UELN.UserID,  
                    UELN.JobEmailNotificationTypeID,  
                    UELN.CountryID,  
                    UELN.StateID,  
                    UELN.IsActive,  
                    UELN.CreatedDate,  
                    UELN.CreatedBy  
             FROM UserEmailLocationNotification UELN WITH (NOLOCK)  
             WHERE UELN.UserID = @UserID  
                   AND UELN.IsActive = 1;  
     -- Get user delegate info and will return two tables : one for getting active delegate info and another for it's history  
     -- added by vaibhavi raval on 10 May 2021  
             EXEC Usp_Get_UserDelegateInfo  
                  @UserID;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.Usperrorhandling;  
         END CATCH;  
     END;

GO


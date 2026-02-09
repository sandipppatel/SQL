

CREATE PROCEDURE [usp_Service_App_GetSourceProsNotification] 

/*
Author		 : Toseef Khilji
Updated On	 : 16 May 2024
Description	 : Fecth records for notification
Parameters	 : exec [usp_Service_GetSourceProsNotification]  60
---Change History---
--Sr.No		Updated date		Updated By		             Description 
*/
--DECLARE
@Interval INT = 0  ---- Interval should be consider as a minutes.
 AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= getdate()

		  SELECT 
				CN.RTNCloudNotificationID,
				UT.DeviceTokenID AS TokenID,
				Url = '',
				MsgBody = REPLACE(
				REPLACE(
				    REPLACE(
					   REPLACE(
						  REPLACE(
							 REPLACE(NS.MessageBody,'#CandidateName#',  ISNULL(CM.CandidateName,''))
								,'#ReqCode#', ISNULL(JTM.JobTitleText,''))
							 ,'#CandidateFirstName#',Left( ISNULL(CM.CandidateName,''), charindex(' ',  ISNULL(CM.CandidateName,'')) )) 
						  ,'#ReqID#',  ISNULL(CN.RequirementId,''))
					    ,'#CandidateID#', ISNULL(CN.CandidateID,''))
				    ,'#ActionID#', ISNULL(cn.ActionID,''))
				    ,
				MsgTitle = REPLACE(
				REPLACE(
				    REPLACE(
					   REPLACE(
						  REPLACE(
							 REPLACE(NS.MessageTitle,'#CandidateName#',  ISNULL(CM.CandidateName,''))
								,'#ReqCode#', ISNULL(JTM.JobTitleText,''))
							 ,'#CandidateFirstName#',Left( ISNULL(CM.CandidateName,''), charindex(' ',  ISNULL(CM.CandidateName,'')) )) 
						  ,'#ReqID#',  ISNULL(CN.RequirementId,''))
					    ,'#CandidateID#', ISNULL(CN.CandidateID,''))
				    ,'#ActionID#', ISNULL(cn.ActionID,''))
				    ,OSPlateform AS Platform 
             FROM RTNCloudNotification CN WITH(NOLOCK)
				INNER JOIN CandidateTokenTxn UT WITH (NOLOCK) ON UT.CandidateID = CN.CandidateID
				  INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID
				  INNER JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
				  inner join RequirementMaster RM  WITH (NOLOCK) ON RM.RequirementID = CN.RequirementID
				  INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				  INNER JOIN vw_CandidateBasicDetail CM  WITH(NOLOCK) ON CM.CandidateID = CN.CandidateID
             WHERE UT.IsActive = 1
                   AND CONVERT(DATETIME, CN.NotificationRequestDateTime ) <= CONVERT(DATETIME, @Time)         
			    AND CN.IsSend = 0
			    AND CN.SendDatetime IS NULL
			    AND isnull(CN.ActionID,0) in (0,3,5)
			    AND CN.NotificationID in (10,11,12)

			    UNION ALL

		  SELECT 
				CN1.RTNCloudNotificationID,
				UT.DeviceTokenID AS TokenID,
				Url = '',
				MsgBody = REPLACE(NS.MessageBody,'#NoofJobs#',  ISNULL((Select Count(1) from  JobAlertTxn JAT WITH(NOLOCK)  WHERE JAT.JobAlertMasterID = JAM.JobAlertMasterID  ),'')),
				MsgTitle = NS.MessageTitle 
				,OSPlateform AS Platform 
             FROM RTNCloudNotification CN1 WITH(NOLOCK)
				INNER JOIN JobAlertMaster JAM WITH(NOLOCK) ON JAM.JobAlertMasterID = CN1.JobAlertID
				INNER JOIN vw_CandidateBasicDetail CM  WITH(NOLOCK) ON  LTRIM(LTRIM(CM.Email))  = LTRIM(LTRIM(JAM.Email))
				INNER JOIN CandidateTokenTxn UT WITH (NOLOCK) ON UT.CandidateID = CM.CandidateID
				  INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN1.NotificationID
				  INNER JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
             WHERE UT.IsActive = 1
                   AND CONVERT(DATETIME, CN1.NotificationRequestDateTime ) <= CONVERT(DATETIME, @Time)         
			    AND CN1.IsSend = 0
			    AND CN1.ActionID in (15)
			    AND CN1.NotificationID in (17)
			    AND CN1.SendDatetime is NULL		  

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


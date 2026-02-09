

CREATE PROCEDURE [Usp_SC_App_JobSeeker_Get_RTNCloudNotification]
/*
Author		 : Toseef Khilji
Updated On	 : 17 May 2024
Description	 : Fecth notification records for candidate
Parameters	 : EXEC [dbo].[Usp_RTN_Get_RTNCloudNotification] @CandidateID = 1243211, @ActionID = 16
*/
--DECLARE
 @PageNo INT = 1
,@PageSize INT = 10
,@CandidateID INT = 0 ---- Interval should be consider as a minutes.
,@ActionID varchar(20) = '0'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= getdate()
		   DECLARE @cnt int = 1, @firstRecord int	
		   SET @firstRecord = (@pageNo - 1) * @pageSize 
		 
		 SELECT *, Count(1) OVER() TotalCount FROM (
		  SELECT DISTINCT
				--CN.RTNCloudNotificationID,
				CN.ActionID,
				CASE WHEN CN.ActionID = 1 THEN 'Applied'
					WHEN CN.ActionID in (16, 17) THEN NS.MessageTitle
				    ELSE AM.ActionName END ActionName
				,MsgBody =REPLACE((CASE 
				     WHEN CN.ActionID = 1 THEN 
					   'Thank you for applying to the ' + ISNULL(JTM.JobTitleText,'') + ' position ' +  ISNULL(RM.RequirementCode,'') +'.' 
				    WHEN CN.ActionID = 4 THEN   
					   'You have been shortlisted for an interview.' 
				    WHEN CN.ActionID in (3,5) THEN   
					   REPLACE(NS.MessageBody,'#ReqCode#', ISNULL(JTM.JobTitleText,''))
				    WHEN CN.ActionID = 7 THEN   
					   'We are pleased to inform you that you have been selected for the position of '  + ISNULL(JTM.JobTitleText,'') + '.'
					WHEN CN.ActionID = 16 THEN 
						NS.MessageBody
					WHEN CN.ActionID = 17 THEN 
                    		NS.MessageBody
						-- (Select REPLACE (NS.MessageBody,'#DateTime#', Concat(STUFF(CONVERT(VARCHAR(12), e.StartDate , 107), 1,3,DATENAME(month,e.StartDate)), ' at ', 
						-- stuff(FORMAT (CAST('2021-01-09 ' + CONVERT( VARCHAR(8), e.[StartTime]) as datetime), 'hh:mm:ss tt') , 6,3,'') ))
					    -- FROM EventsCalendar e WITH(NOLOCK) Where e.EventsCalendarID = CN.EventsCalendarID)
					END
				    ), '"','')
				    ,CN.RequirementID
				    ,RM.RequirementCode
				    ,CN.CandidateID
				    ,CM.CandidateName
				    ,JTM.JobTitleText
				    ,CONVERT(VARCHAR(20), CN.NotificationRequestDateTime, 107)  NotificationRequestDateTime
				    --,Count() OVER() TotalCount
					,CN.NotificationRequestDateTime as dt
             FROM RTNCloudNotification CN WITH(NOLOCK)
				  LEFT JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID
				  LEFT JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
				  INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = CN.RequirementID
				  INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				  LEFT JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID  = cn.ActionID
				  INNER JOIN vw_CandidateBasicDetail CM  WITH(NOLOCK) ON CM.CandidateID = CN.CandidateID
             WHERE CN.CandidateID = @CandidateID     
				AND (((@ActionID = '0' OR @ActionID IS NULL) AND 1=1)
					   or 
					   (@ActionID <> '0' AND CN.ActionID in (Select DATA from DBO.split(@ActionID,','))))

	   UNION ALL
			  SELECT DISTINCT --CN1.RTNCloudNotificationID,
				    15 ActionID,
				    'Match found' as ActionName
				    ,MsgBody = 'Looks like there are '+ LTRIM(STR((Select Count(1) FROM JobAlertTxn JAT WITH(NOLOCK) WHERE JAT.JobAlertMasterID = CN1.JobAlertID))) +' matching jobs nearby.'
					   ,NULL RequirementID
					   ,NULL RequirementCode
					   ,CM.CandidateID
					   ,CM.CandidateName
					   ,NULL JobTitleText
					   ,CONVERT(VARCHAR(20), CN1.NotificationRequestDateTime, 107)  NotificationRequestDateTime
					   --,Count(1) OVER() TotalCount
					,CN1.NotificationRequestDateTime as dt
			  FROM RTNCloudNotification CN1 WITH(NOLOCK)
					 LEFT JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN1.NotificationID
					 LEFT JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
					 INNER JOIN JobAlertMaster JAM WITH(NOLOCK) ON JAM.JobAlertMasterID = CN1.JobAlertID
					 INNER JOIN vw_CandidateBasicDetail CM  WITH(NOLOCK) ON CM.Email = JAM.email
			  WHERE CN1.ActionID in (Select DATA from DBO.split(@ActionID,','))
				   AND CM.CandidateID = @CandidateID


				    )CN

		  ORDER BY CN.dt DESC
		  OFFSET @firstRecord  Rows 
				Fetch Next @pageSize ROws Only OPTION (RECOMPILE);

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


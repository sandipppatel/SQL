


CREATE PROCEDURE [dbo].[Usp_IU_Job_EventScheduleForInterview]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 26/06/2019
--	Description	:  Interview Schedule Notification event should set in Event Calender
/*  
     Select * from CloudNotification Where NotificationID in (2,3)
     Parameters	: EXEC  [dbo].[Usp_IU_Job_EventScheduleForInterview]
=============================================
*/
AS
     BEGIN
         BEGIN TRY

             SET NOCOUNT ON;

		  IF OBJECT_ID('tempdb..#TempInv') IS NOT NULL
			 BEGIN
				DROP TABLE #TempInv
			 END

             DECLARE @Time DATETIME= GETDATE(), @SiteUrl Varchar(150) = NULL;
		   Select @SiteUrl = KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'SiteURL';

             ;WITH AD
                  AS (
			   SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             IM.InterviewDateTime AS NotificationRequestDateTime,
                             2 NotificationID,
					    CONVERT(DATEtime, IM.InterviewDateTime)  InterviewDateTime
					    ,RM.CompanyID
					    ,s.SelectionID
                      FROM InterviewMaster IM WITH (NOLOCK)
                           INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  
                           CROSS APPLY
                      (
                          SELECT  
                                 UM.UserID
                          FROM RequirementUserTxn RUT WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON (RUT.TeamLead = UM.UserID
																OR RUT.AccountManager = UM.UserID)
																WHERE  RUT.RequirementID = RM.RequirementID
																AND um.IsActive = 1

				    UNION 
				    Select CH.TeamLeadID AS UserID from ClientHolding CH WITH(NOLOCK)
								    Where CH.ClientID = RM.ClientID

				    UNION 
				    Select RAT.UserID from RequirementAssignTxn RAT WITH(NOLOCK)
								    Where RAT.RequirementID = RM.RequirementID

                      ) xx
                       WHERE 
						  (DATENAME(DW, @Time) = 'Friday'
                                 AND CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, DATEADD(DAY, 3, @Time)))
                                OR (DATENAME(DW, @Time) != 'Friday'
                                    AND CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, DATEADD(DAY, 1, @Time)))     -----------  Get Current Date Value (Means Job should run in Morning or After 12 PM )
					 --  CONVERT(DATE, IM.InterviewDateTime) > = DATEADD(DAY,-365,getdate() )
                           AND IM.InterviewResultID NOT IN(5) -- 5 = Cancelled  

					  UNION ALL

					  SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             IM.InterviewDateTime AS NotificationRequestDateTime,
                             3 NotificationID,
					    CONVERT(DATEtime, IM.InterviewDateTime)  InterviewDateTime
					    ,RM.CompanyID
					    ,s.SelectionID
                      FROM InterviewMaster IM WITH (NOLOCK)
                           INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           
                           CROSS APPLY
                      (
                          SELECT  
                                 UM.UserId
                          FROM RequirementUserTxn RUT WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON (RUT.TeamLead = UM.UserID
																OR RUT.AccountManager = UM.UserID)
																WHERE  RUT.RequirementID = RM.RequirementID
																AND um.IsActive = 1
				    UNION 
				    Select CH.TeamLeadID AS UserID from ClientHolding CH WITH(NOLOCK)
								    Where CH.ClientID = RM.ClientID

				    UNION 
				    Select RAT.UserID from RequirementAssignTxn RAT WITH(NOLOCK)
								    Where RAT.RequirementID = RM.RequirementID

                      ) xx
                       WHERE CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, @Time)
                           AND IM.InterviewResultID NOT IN(5) -- 5 = Cancelled  
                  )
                  
			   

			   Select 'Interview Reminder' Subject, 
				[Subject] AS DESCription, 
				CAST( NotificationRequestDateTime AS DATE) StartDate,
				CAST( NotificationRequestDateTime AS DATE) EndDate,
				CAST( NotificationRequestDateTime AS Time) StartTime,
				CAST( DATEADD(MINUTE,5 ,NotificationRequestDateTime) AS Time) EndTime,
				'#3aaf85' Col,
				0 IsFullDay,0 IsRecurring,
				CompanyID,
				55 CreatedBy,
				GETDATE() CreateDAte,
				NULL ParentEventsCalendarID,
				RequirementID,
				UserID,
				SelectionID,
				ROW_NUMBER() OVER(Partition BY SelectionID ORDER BY SelectionID) RN,
				DENSE_RANK() OVER( ORDER BY SelectionID ) RankNo,
				PreSched 
				INTO #TempInv
				FROM (
					SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                DATEADD(HOUR, -2, NotificationRequestDateTime) AS NotificationRequestDateTime,
                                8 AS NotificationID,
						  InterviewDateTime,
						  CompanyID,
						  SelectionID,
						  Subject = REPLACE( 
										  REPLACE( 'Interview due for #CandidateName# in next 2 hours for #ReqCode#',
																'#CandidateName#' ,
																'<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(CandidateName,'-') + '</a>' )
												,'#ReqCode#' ,
												'<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(RequirementCode,'-') + '</a>')

						  ,0 PreSched
                         FROM AD
                         WHERE NotificationID = 3

					
                         UNION ALL
                         SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                DATEADD(DAY, -1, NotificationRequestDateTime) AS NotificationRequestDateTime,
                                2 AS NotificationID,
						  InterviewDateTime,
						  CompanyID,
						  SelectionID,
						  Subject =  REPLACE( 
						  REPLACE( 
										  REPLACE( 'Interview due for #CandidateName# on #Date# for #ReqCode#',
																'#CandidateName#' ,
																'<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(CandidateName,'-') + '</a>' )
												,'#ReqCode#' ,
												'<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(RequirementCode,'-') + '</a>')
						  ,'#Date#',LTRIM(CAST(NotificationRequestDateTime AS VARCHAR(20))))
						  ,1 PreSched
                         FROM AD
					WHERE NotificationID = 2
					 )X
					 ORDER BY RequirementID


				     
				    DECLARE @MIN INT = 1, @MAX INT  = 0 

				    Select @MAX = MAX(RANKNo) from #TempInv WITH(NOLOCK)
				    --Select * from #TempInv WITH(NOLOCK)

				    WHILE @MIN	 < = @MAX
				    BEGIN
					   DECLARE @EventsCalendarID INT  = 0

					    INSERT INTO EventsCalendar
						   ([Subject],
						    [Description],
						    StartDate,
						    EndDate,
						    StartTime,
						    EndTime,
						    ThemeColor,
						    IsFullDay,
						    IsRecurring,
						    CreatedBy,
						    CreatedDate,
						    CompanyID
						   )
					   SELECT DISTINCT 
						  [Subject],
						  [DESCription],
						  StartDate,
						  EndDate	,
						  StartTime,
						  EndTime	, 
						  Col	,
						  IsFullDay	,
						  IsRecurring	,
						  CreatedBy	,
						  CreateDAte	,
						  CompanyID	from #TempInv WITH(NOLOCK) Where RankNo = @MIN and RN = 1;

						  SET @EventsCalendarID = IDENT_CURRENT('EventsCalendar');
			 
					   IF @EventsCalendarID > 0 
						  BEGIN
							 INSERT INTO EventsInvitation(
								UserID,
								EventsCalendarID,
								DateSent,
								CompanyID	  )
							 SELECT UserID,@EventsCalendarID, GETDATE(), CompanyID
						 				  from #TempInv WITH(NOLOCK) Where RankNo = @MIN AND UserID IS NOT NULL ;

								INSERT INTO EventsFollowUp
								    (EventsCalendarID,
									   SelectionID,
									   FollowUpTypeID,
									   CompanyID)
									   SELECT @EventsCalendarID, 
												SelectionID, 
												2, 
												CompanyID  
									   FROM #TempInv WITH(NOLOCK) 
											 Where RankNo = @MIN 
												    --AND PreSched =1 
													and RN = 1;

						  END


				    SET @MIN = @MIN + 1
				    END

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


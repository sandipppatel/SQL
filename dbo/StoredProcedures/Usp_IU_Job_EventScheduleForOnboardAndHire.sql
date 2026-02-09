CREATE PROCEDURE [dbo].[Usp_IU_Job_EventScheduleForOnboardAndHire]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 27/06/2019
--	Description	:  On Board and Hired Schedule Notification event should set in Event Calender
/*  
     Parameters	: EXEC  [dbo].[Usp_IU_Job_EventScheduleForOnboard&Hire]
*/
--=============================================
AS
     BEGIN
         BEGIN TRY

             SET NOCOUNT ON;

		  IF OBJECT_ID('tempdb..#TempInv') IS NOT NULL
			 BEGIN
				DROP TABLE #TempInv
			 END

             DECLARE @Time DATETIME= GETDATE()-382, @SiteUrl Varchar(150) = NULL;
		   Select @SiteUrl = KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'SiteURL';

             ;WITH AD
                  AS (
			   SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             CONVERT( datetime, ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS NotificationRequestDateTime,
                             0 NotificationID
					    ,CONVERT(datetime, ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate))  EmploymentStartDate
					    ,RM.CompanyID
					    ,s.SelectionID,
					    'Incoming new hire' Subject
                      FROM MultipleSelection MS WITH (NOLOCK)
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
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
                      WHERE (DATENAME(DW, @Time) = 'Friday'
                                 AND CONVERT(DATE, E.EmploymentStartDate) = CONVERT(DATE, DATEADD(DAY, 3, @Time)))
                                OR (DATENAME(DW, @Time) != 'Friday'
                                    AND CONVERT(DATE, E.EmploymentStartDate) = CONVERT(DATE, DATEADD(DAY, 1, @Time)))  -----------  Get Current Date Value (Means Job should run in Morning or After 12 PM )
                           AND OAM.HiringStatusID = 2 ---- Hirring Status ID = 2 means Hired
                           AND MS.ActionTaken = 7

			   )
			   

			   Select  Subject, 
				 [DESCription], 
				CAST( NotificationRequestDateTime AS DATE) StartDate,
				CAST( NotificationRequestDateTime AS DATE) EndDate,
				'10:00:00' StartTime,
				'10:05:00' EndTime,
				'#55acee' Col,
				0 IsFullDay,0 IsRecurring,
				CompanyID,
				55 CreatedBy,
				GETDATE() CreateDAte,
				NULL ParentEventsCalendarID,
				RequirementID,
				UserID,
				SelectionID,
				ROW_NUMBER() OVER(Partition BY SelectionID ORDER BY SelectionID) RN,
				DENSE_RANK() OVER( ORDER BY SelectionID ) RankNo 
				INTO #TempInv
				FROM (
					SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                DATEADD(day, -1, NotificationRequestDateTime) AS NotificationRequestDateTime,
						  EmploymentStartDate,
						  CompanyID,
						  SelectionID,
						  [DESCription] = REPLACE( 
												REPLACE( 
												    REPLACE( 'New hire #CandidateName# on #Date# for #ReqCode#',
																		  '#CandidateName#' ,
																		  '<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(CandidateName,'-') + '</a>' )
														  ,'#ReqCode#' ,
														  '<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(RequirementCode,'-') + '</a>')
														  ,'#Date#',LTRIM(CAST(EmploymentStartDate AS VARCHAR(20))))

						  ,0 PreSched
						  ,Subject
                         FROM AD
                     
					
     --                    UNION ALL
     --                    SELECT IsSend,
     --                           UserID,
     --                           CandidateID,
     --                           CandidateName,
     --                           RequirementID,
     --                           RequirementCode,
     --                           InterviewDateTime AS NotificationRequestDateTime,
     --                           2 AS NotificationID,
					--	  InterviewDateTime,
					--	  CompanyID,
					--	  SelectionID,
					--	  Subject = REPLACE( 
					--					  REPLACE( 'Interview due for #CandidateName# in next day for #ReqCode#',
					--											'#CandidateName#' ,
					--											'<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(CandidateName,'-') + '</a>' )
					--							,'#ReqCode#' ,
					--							'<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(RequirementCode,'-') + '</a>')
						  
					--	  ,1 PreSched
     --                    FROM AD
					--WHERE NotificationID = 2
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
						  Subject	,
						  DESCription	,
						  StartDate	,
						  EndDate	,
						  StartTime	,
						  EndTime	, 
						  Col	,
						  IsFullDay	,
						  IsRecurring	,
						  CreatedBy	,
						  CreateDAte	,
						  CompanyID	from #TempInv WITH(NOLOCK) Where RankNo = @MIN;

						  SET @EventsCalendarID = IDENT_CURRENT('EventsCalendar');
			 
					   IF @EventsCalendarID > 0 
						  BEGIN
							 INSERT INTO dbo.EventsInvitation(
								UserID,
								EventsCalendarID,
								DateSent,
								CompanyID	  )
							 SELECT UserID,@EventsCalendarID, GETDATE(), CompanyID
						 				  from #TempInv WITH(NOLOCK) Where RankNo = @MIN AND UserID IS NOT NULL;

								 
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


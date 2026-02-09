CREATE PROCEDURE [dbo].[Usp_IU_Job_EventScheduleForUpcomingEndDate]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 27/06/2019
--	Description	:  Hot List Candiate's Schedule meeting should set in Event Calender
/*  
     Parameters	: EXEC  [dbo].[Usp_IU_Job_EventScheduleForHotlistCandidate]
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

             DECLARE @Time DATETIME= GETDATE() - 365, @SiteUrl Varchar(150) = NULL;
		   Select @SiteUrl = KeyValue from AppConfig WITH(NOLOCK) Where CompanyID =1 and KeyText = 'SiteURL';

             ;WITH AD
                  AS (
 SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             ISNULL(CM.FirstName, '')+' '+ISNULL(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode
                             ,CONVERT(datetime, a.EmploymentExpectedEndDate) AS NotificationRequestDateTime,
                             0 NotificationID
					    ,CONVERT(datetime, a.EmploymentExpectedEndDate)  EmploymentExpectedEndDate
					    ,RM.CompanyID
					    ,s.SelectionID,
					    'Upcoming project completion' Subject
 
FROM Selection S WITH (NOLOCK)
     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
     INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID

     INNER JOIN OfferAcceptedTXN Otxn WITH (NOLOCK) ON Otxn.MultipleSelectionID = MS.MultipleSelectionID
     INNER JOIN EmploymentOfferAcceptedTXN Etxn WITH (NOLOCK) ON Etxn.OfferAcceptedTXNID = Otxn.OfferAcceptedTXNID
     INNER JOIN Employment Emp WITH (NOLOCK) ON Emp.EmploymentOATXNID = Etxn.EmploymentOATXNID
     INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = Otxn.OfferAcceptedID 

 
     INNER JOIN EmploymentProjectStatusDetail EWCL WITH (NOLOCK) ON EWCL.EmploymentOATXNID = Etxn.EmploymentOATXNID
     INNER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSM.EmploymentProjectStatusMasterID = EWCL.EmploymentProjectStatusMasterID
     LEFT OUTER JOIN
		  (
			 SELECT EmploymentOATXNID,
				   EmploymentExpectedEndDate,
				   RANK() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
			 FROM EmploymentEnd
		  ) a 
			 ON a.EmploymentOATXNID = Etxn.EmploymentOATXNID AND destrank = 1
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

							 --UNION 
							 --Select RAT.UserID from RequirementAssignTxn RAT WITH(NOLOCK)
								--			 Where RAT.RequirementID = RM.RequirementID
						) xx
			 WHERE EWCL.EmploymentProjectStatusMasterID IN(1, 10, 11)
				 AND CAST(a.EmploymentExpectedEndDate as DATE) = CAST(DATEADD(DAY, 46, @Time) AS DATE)
 
			   )
			   

			   Select  Subject, 
				 [DESCription], 
				CAST( @Time AS DATE) StartDate,
				CAST( @Time AS DATE) EndDate,
				'10:15:00' StartTime,
				'10:20:00' EndTime,
				'#c0392b' Col,
				0 IsFullDay,0 IsRecurring,
				CompanyID,
				55 CreatedBy,
				@Time CreateDAte,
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
						  NotificationRequestDateTime,
						  EmploymentExpectedEndDate,
						  CompanyID,
						  SelectionID,
						  [DESCription] = REPLACE( 
												REPLACE( 
												    REPLACE( 'Upcoming end date of #CandidateName# on #Date# for #ReqCode#',
																		  '#CandidateName#' ,
																		  '<a href="'+@SiteUrl+'/Candidate/Details/'+ LTRIM(STR(CandidateID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(CandidateName,'-') + '</a>' )
														  ,'#ReqCode#' ,
														  '<a href="'+@SiteUrl+'/Requirement/Details/'+ LTRIM(STR(RequirementID)) +'" style="text-decoration: underline;" target="_blank">' + ISNULL(RequirementCode,'-') + '</a>')
														  ,'#Date#',LTRIM(CAST(EmploymentExpectedEndDate AS VARCHAR(20))))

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


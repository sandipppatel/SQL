CREATE PROCEDURE [Beta_Usp_Report_OverallPerformanceSummary_Daily]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 02-04-2020
	-- Description	: Summary of Overall Performance Report
	-- Parameters	: Exec [Beta_Usp_Report_OverallPerformanceSummary_Daily]  
	-- Update on	: Fetch record Only onBoarded	client (ClientType = 3 ). Updated By Sweta Rana on 11-03-2020
	-- =============================================	
AS
BEGIN
    
	BEGIN TRY
	
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;
		
		DECLARE @InHouseClientID INT=110

		DECLARE @StartDate DATETIME,@EndDate DATETIME
		SET @EndDate = GETDATE()  
		
		If DATENAME(dw,GETDATE()) = 'Monday'
		BEGIN
			 SET @StartDate = DATEADD(MINUTE, -4320 , GETDATE())  
		END
		ELSE
		BEGIN
			 SET @StartDate = DATEADD(MINUTE, -1439, GETDATE())  
		 END


		
--user goal 
			DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)
			DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal INT ,HiresGoal INT,InterviewGoal INT,GPGoal INT)

			declare @DefaultGoal INT=1
			

			DECLARE @datediff INT=DATEDIFF(DAY,@startDate,@EndDate)
			DECLARE @Month INT=0
			IF(@datediff>=28)
				BEGIN
					SELECT @Month=DateDiff(Month, @startDate, dateadd(day,1,EOMONTH(@EndDate)))
				END
			
			;WITH ctedaterange AS
						 (SELECT @StartDate as dates
						 ,DATEpart(dw,CAST(@StartDate as  DATE)) as DayofWkNum
						 ,DATENAME(dw,@StartDate) as theDayName
						  UNION ALL
						  SELECT  DATEADD(day, 1, dates)
						  ,DATEpart(dw,CAST(DATEADD(day, 1, dates) as  DATE)) as DayofWkNum
						  ,DATENAME(dw,DATEADD(day, 1, dates)) as theDayName
						FROM ctedaterange
						   WHERE DATEADD(day, 1, dates) <= @EndDate
						 )
					 INSERT INTO @Weeks(Dates,theDayName,DayofWkNum)
					SELECT [dates],theDayName,DayofWkNum              
					FROM   ctedaterange where DayofWkNum not in (1,7)
					OPTION (maxrecursion 0)

			IF(@Month>0)
				BEGIN
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)
					SELECT up.UserID
					,TotalSubmissionGoals=(SubmissionGoal)*@Month
					,TotalInterviewGoals=(InterviewGoal)*@Month
					,TotalHiresGoals=(StartGoal)*@Month
					,TotalGPGoal=(GPGoal)*@Month
					 from userperformancegoals up WITH(NOLOCK)				
						where up.GoalStartDate<=@Startdate AND up.GoalEndDate>=@EndDate	
				END
			ELSE
				BEGIN
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal)
					SELECT up.UserID
					,TotalSubmissionGoals=CASE WHEN SUM(SubmissionGoal)<=1 THEN @DefaultGoal ELSE SUM(SubmissionGoal) END 
					,TotalInterviewGoals=CASE WHEN SUM(InterviewGoal)<=1 THEN @DefaultGoal ELSE SUM(InterviewGoal) END
					,TotalHiresGoals=CASE WHEN SUM(HiresGoal)<=1 THEN @DefaultGoal ELSE SUM(HiresGoal) END 
					,TotalGPGoal=CASE WHEN SUM(GPGoal)<=1 THEN @DefaultGoal ELSE SUM(GPGoal)  END
					 FROM @Weeks
					INNER JOIN Beta_vw_User_Goals up WITH(NOLOCK)				
						ON Dates between up.GoalStartDate AND up.GoalEndDate					
					GROUP BY USERID				
				END
			
		  
			--end of the user goal




			DECLARE @ClientTypeOnBoard INT=3
						
			IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			BEGIN
				DROP TABLE #TRequirementIDs
			END

			TRUNCATE Table TempRequirementPerformance
			TRUNCATE Table TempRequirementPerformance24hrs
			TRUNCATE table TempRequirementPerformanceSummary
			
			

			Create Table #TRequirementIDs(
				RequirementID INT )
			Create Clustered Index IX_TRequirementIDs_RequirementID on #TRequirementIDs(RequirementId desc)
			
			
			INSERT INTO #TRequirementIDs(RequirementID)

			Select distinct RequirementID FROM 
				 RequirementMaster RM WITH(NOLOCK) 
				 inner join ClientMaster CM  WITH(NOLOCK) on CM.ClientID=RM.ClientID
				WHERE   CAST( RM.CreatedDate AS DATETIME) BETWEEN  @StartDate AND @Enddate
					AND CM.ClientTypeID = @ClientTypeOnBoard
					AND RM.ClientID <> @InHouseClientID 
			/* 
			UNION 		
			Select distinct S.RequirementID FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID	
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID					
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND ((CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATETIME) 
										BETWEEN  CAST(ISNULL(@StartDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATETIME)
											AND CAST(ISNULL(@EndDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATETIME)
							)																			
						OR
							(CAST( OAM.CreatedDate AS DATETIME) BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATETIME)
							AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATETIME)))
					AND CM.ClientTypeID = @ClientTypeOnBoard

					
			UNION 		
			Select distinct S.RequirementID FROM InterviewMaster IM WITH (NOLOCK)
				INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID					
				WHERE 
				SS.ActionID >=  5 
				AND MS.ActionTaken = 5
				AND SS.ActionID not IN (8,9,10)
				AND (CAST( IM.InterviewDateTime AS DATETIME) 
								BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATETIME)
									AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATETIME))			
				AND CM.ClientTypeID = @ClientTypeOnBoard
				*/

		 

			Insert into TempRequirementPerformance(
			RequirementID,Assessment,Prospective,ReadyToSubmit,Submission,Shortlisted,Interview,OfferReceived,OfferAccepted,NotSubmitted,Rejected,Withdraw
			,RequirementCode,CityName,StateName,RegionName,ClientName,JobTitleText,CategoryName,BillRate,BillRateType,PayRate,StatusName
			,PositionsOpened,Slots,TotalPS,CreatedDate,CreatedTime,ModifiedDate,ModifiedTime,AccountManagerID,AccountManager,TeamLead,TeamLeadID
			,TotalResources,PresentResources,CompanyID,DailySubAverageRequired			
			,ClubName,PriorityCategoryName,ReqPriority,ServiceDeliveryManagerName,ServiceDeliveryManagerID
			)
				SELECT RM.RequirementID,
					Assessment = (SELECT COUNT(MS.ActionTaken)
										FROM MultipleSelection MS WITH (NOLOCK)
										INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
										INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
										INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
										WHERE MS.ActionTaken = 1
											AND CAST( MS.ActionTakenDate AS DATETIME) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
											AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)			 
											AND S.RequirementID = TM.RequirementID
										)
					,Prospective = (SELECT COUNT(MS.ActionTaken)
										FROM MultipleSelection MS WITH (NOLOCK)
										INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
										INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
										INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
										WHERE MS.ActionTaken = 2
											AND CAST( MS.ActionTakenDate AS DATETIME) BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
											AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)			 
											AND S.RequirementID = TM.RequirementID
										)					
					,ReadyToSubmit = (SELECT COUNT(0)
											FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
											INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
											
											WHERE (SS.ActionID = 3)
												AND (SM.SubmissionStatus = 1)
												AND CAST( MS.ActionTakenDate AS DATETIME) 
													BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)			 
										AND  S.RequirementID = TM.RequirementID
									)			
					,Submission = (SELECT COUNT(0) 
										FROM MultipleSelection AS MS WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
											INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
											INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
											WHERE MS.ActionTaken = 3
												AND SM.SubmissionStatus = 2
												AND SS.ActionID >= 3
												--AND SS.ActionID Not IN (8,9,10)
												AND CAST( MS.ActionTakenDate AS DATETIME) 
													BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
														AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)			 
												AND  S.RequirementID = TM.RequirementID
									)
					 ,Shortlisted = (SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN dbo.ShortlistedMaster AS SM WITH (NOLOCK) ON SM.MultipleSelectionID = MS.MultipleSelectionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE MS.ActionTaken = 4
											AND SS.ActionID >= 4
											AND (Ss.ActionID NOT IN (8,9,10))
											AND (MS.ActionTaken NOT IN (8,9,10))
											AND CAST( MS.ActionTakenDate AS DATETIME) 
												BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)	
											AND S.RequirementID = TM.RequirementID
									)	
					 ,Interview =  (SELECT COUNT(0)
									FROM InterviewMaster IM WITH (NOLOCK)
											INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
											INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
											INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
											INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
											WHERE 
											  SS.ActionID >=  5 and MS.ActionTaken = 5
																and SS.ActionID not IN (8,9,10)
													and CAST( IM.InterviewDateTime AS DATETIME) 
																	BETWEEN  CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATETIME)
																		AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATETIME)			 
										AND S.RequirementID = TM.RequirementID
									)
					 ,[OfferReceived] = ( SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.OfferReceivedTXN AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN dbo.OfferReceivedMaster AS SM WITH (NOLOCK) ON SM.OfferReceivedID  =  ORT.OfferReceivedID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE MS.ActionTaken >= 6
											AND (Ss.ActionID NOT IN (8,9,10))
											AND (MS.ActionTaken NOT IN (8,9,10))
											AND CAST( MS.ActionTakenDate AS DATETIME) 
												BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)	
											AND S.RequirementID = TM.RequirementID)
					 
					 ,[OfferAccepted] = ( Select Count(1) from 
						(SELECT S.SelectionID as a
								FROM dbo.Selection AS S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
								INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
								INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
								INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								WHERE SS.ActionID = 7
									AND Ms.actionTaken = 7
									AND OAM.HiringStatusID = 2
									AND CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATETIME) 
										BETWEEN  CAST(ISNULL(@StartDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATETIME)
											AND CAST(ISNULL(@EndDate,  ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATETIME)
									AND  S.RequirementID = RM.RequirementID
							UNION
							SELECT S.SelectionID as a FROM dbo.Selection AS S WITH (NOLOCK)
									INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
									INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
									INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
									INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
									inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
									WHERE SS.ActionID = 7
										AND Ms.actionTaken = 7
										AND OAM.HiringStatusID = 1
										AND CAST( OAM.CreatedDate AS DATETIME) 
											BETWEEN  CAST(ISNULL(@StartDate, OAM.CreatedDate) AS DATETIME)
												AND CAST(ISNULL(@EndDate, OAM.CreatedDate) AS DATETIME)		
										AND S.RequirementID = RM.RequirementID) as xx
					 )
					 ,[NotSubmitted] = ( SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.NotSubmittedMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE CAST( MS.ActionTakenDate AS DATETIME) 
												BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)	
											AND S.RequirementID = tm.RequirementID
											AND SS.ActionID >=  8 and MS.ActionTaken = 8
											)
					 ,[Rejected] = ( SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.RejectedMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE CAST( MS.ActionTakenDate AS DATETIME) 
												BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)	
											AND S.RequirementID = tm.RequirementID
											AND SS.ActionID >=  9 and MS.ActionTaken = 9
											)
					 ,[Withdraw] = ( SELECT count(0)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.WithdrawMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE CAST( MS.ActionTakenDate AS DATETIME) 
												BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATETIME)
													AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATETIME)	
											AND S.RequirementID = tm.RequirementID
											AND SS.ActionID >=  10 and MS.ActionTaken = 10
											)
					,RM.RequirementCode
					,isnull(rcm.CityName,'') as CityName
					,isnull(stateMst.StateName,'') as StateName
					,isnull(regionMst.RegionName,'') as RegionName
					,CM.ClientName
					,JTM.JobTitleText
					,CCM.CategoryName
					,isnull(RR.BillRateFromClient, 0) AS BillRate
					,isnull(RTM.PayRateTypeText, '-') as BillRateType
					,isnull(RR.PayRateToCandidate, 0) as PayRate
					,SM.StatusName
					,RM.PositionsOpened
					,RM.Slots
					,CASE 
						WHEN PositionsOpened = 0
							OR PositionsOpened IS NULL
							THEN CASE 
									WHEN Slots = 0
										OR Slots IS NULL
										THEN 0
									ELSE Slots
									END
						ELSE CASE 
								WHEN Slots = 0
									OR Slots IS NULL
									THEN PositionsOpened
								ELSE (PositionsOpened * Slots)
								END
						END AS TotalPS
					,CreatedDate=Convert(varchar,RM.CreatedDate,101) +' '+ Convert(varchar,RM.CreatedDate,108) 
					,CreatedTime=Convert(varchar,RM.CreatedDate,108) 
					,[ModifiedDate] = Convert(varchar,RM.ModifiedDate,101)
					,[ModifiedTime] = Convert(varchar,RM.ModifiedDate,108) 
					,AccountManagerID=UAM.UserID
					,AccountManager=UAM.DisplayUserName
					,TeamLead = ISNULL(UTL.DisplayUserName, UAM.DisplayUserName)
					,TeamLeadID = ISNULL(UTL.UserID , UAM.UserID)
					,TotalResources = (Select Count(1) from UserReportAuthority URA inner join UserMaster UM 
									ON UM.UserID = URA.UserID   Where IsActive = 1 AND  ParentUserID = ISNULL(UTL.UserID,UAM.UserID)) 
					,PresentResources = (Select COUNT(1) from UserAttendance UA WITH(NOLOCK) 
							Where CAST(UA.InTime as DATETIME) = CAST(@StartDate AS DATETIME)
							AND Exists (Select 1  from UserReportAuthority  URA
								inner join UserMaster UM  WITH(NOLOCK) ON UM.UserID = URA.UserID   
								Where IsActive = 1 AND  
								URA.UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID)))
						--(Select COUNT(1) from UserAttendance UA WITH(NOLOCK) 
						--	Where CAST(UA.InTime as DATE) = CAST(@StartDate AS date)
						--	AND Exists (Select UserID  from UserReportAuthority WITH(NOLOCK) Where UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID))) 
						--INTO TempRequirementPerformance
						,1 as CompanyID
						,DailySubAverageRequired =  (SELECT SUM(x.cc) FROM ( select sum(UserGoal.TotalSubmissionGoals) as  cc
										   from UserAttendance UA WITH(NOLOCK) 
												INNER JOIN  UserMaster UM  WITH(NOLOCK) ON UM.UserID = UA.UserID   
												LEFT JOIN(
													Select UserID
														,TotalSubmissionGoals=CASE WHEN SUM(SubmissionGoal)=0 THEN 1 ELSE SUM(Convert(int,SubmissionGoal))  END 
														,TotalInterviewGoals=CASE WHEN SUM(InterviewGoal)=0 THEN 1 ELSE SUM(Convert(int,InterviewGoal))  END
														,TotalHiresGoals=CASE WHEN SUM(HiresGoal)=0 THEN 1 ELSE SUM(Convert(int,HiresGoal))  END
														,TotalGPGoal=CASE WHEN SUM(GPGoal)=0 THEN 1 ELSE SUM(Convert(int,GPGoal))  END
													FROM @DateWiseGoals
													GROUP BY UserID
												 )UserGoal On UserGoal.UserID=um.UserID

												INNER JOIN UserReportAuthority  URA WITH(NOLOCK) ON UA.UserID = URA.UserID
												Where IsActive = 1 AND  URA.UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID)
												and  CAST(UA.InTime as DATE) = CAST(@StartDate AS date)
												GROUP BY UM.RoleID ) X)					
					,club.ClubName
					,PCM.PriorityCategoryName
					,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate	THEN 'New Reqs'	ELSE 'Old Reqs' END
					,sdmUser.DisplayUserName
					,sdmUser.UserID
					FROM #TRequirementIDs TM
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
					INNER JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
					LEFT OUTER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager
					LEFT OUTER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead
					LEFT OUTER JOIN UserMaster sdmUser WITH(NOLOCK) ON sdmUser.UserID= rmTxn.SDMID
					
					LEFT OUTER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
					LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
					INNER JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
					LEFT OUTER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID = RST.StatusID
					LEFT OUTER JOIN RequirementRate RR WITH(NOLOCK) ON Rm.RequirementID = RR.RequirementID
					LEFT OUTER JOIN PayRateTypeMaster RTM WITH(NOLOCK) ON RTm.PayRateTypeID = RR.PayRateTypeID
					LEFT OUTER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
					left join RequirementLocation rl on rl.RequirementID=RM.RequirementID
					left join AddressMaster ram on ram.AddressID=rl.AddressID
					left join ZIPCodeMaster rzm on rzm.ZIPCodeID=ram.ZIPCodeID
					left join CityMaster rcm on rcm.CityID=rzm.CityID
					left join StateMaster stateMst on rcm.StateID=stateMst.StateID	
					left join RegionMaster regionMst on regionMst.RegionID = stateMst.RegionID	
					LEFT OUTER JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID
					LEFT OUTER JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CM.PriorityCategoryID
					
					WHERE RM.ClientID <> @InHouseClientID 
					--WHERE CM.ClientTypeID=@ClientTypeOnBoard -- onBoarded	 -- Added By Sweta Rana -- Consider Only OnBoarded Clients		 
					--WHERE --RM.ClientID <> 110 and 
					--UTL.UserID is not null
				
				ORDER BY  TM.RequirementID  DESC;
				 

 
 

				INSERT INTO [dbo].[TempRequirementPerformance24hrs]
						 ([RequirementID]
						 ,[Assessment]
						 ,[Prospective]
						 ,[ReadyToSubmit]
						 ,[Submission]
						 ,[Shortlisted]
						 ,[Interview]
						 ,[OfferReceived]
						 ,[OfferAccepted]
						 ,[NotSubmitted]
						 ,[Rejected]
						 ,[Withdraw]
						 ,[RequirementCode]
						 ,[CityName]
						 ,[StateName]
						 ,[RegionName]
						 ,[ClientName]
						 ,[JobTitleText]
						 ,[CategoryName]
						 ,[BillRate]
						 ,[BillRateType]
						 ,[PayRate]
						 ,[StatusName]
						 ,[PositionsOpened]
						 ,[Slots]
						 ,[TotalPS]
						 ,[CreatedDate]
						 ,[CreatedTime]
						 ,[ModifiedDate]
						 ,[ModifiedTime]
						 ,[IsModified]
						 ,[AccountManagerID]
						 ,[AccountManager]
						 ,[TeamLead]
						 ,[TeamLeadID]
						 ,[TotalResources]
						 ,[PresentResources]
						 ,[ServiceDeliveryManagerName]
						 ,[ServiceDeliveryManagerID]
						 )
				  select 
						 RequirementID
						 ,Assessment
						 ,Prospective
						 ,ReadyToSubmit
						 ,Submission
						 ,Shortlisted
						 ,Interview
						 ,OfferReceived
						 ,OfferAccepted
						 ,NotSubmitted
						 ,Rejected
						 ,Withdraw
						 ,RequirementCode
						 ,CityName
						 ,StateName
						 ,RegionName
						 ,ClientName
						 ,JobTitleText
						 ,CategoryName
						 ,[BillRate]
						 ,[BillRateType]
						 ,[PayRate]
						 ,StatusName
						 ,PositionsOpened
						 ,Slots
						 ,TotalPS
						 ,CreatedDate 
						 ,CreatedTime
						 ,ModifiedDate 
						 ,ModifiedTime
						 ,CASE 
							WHEN (CAST(ModifiedDate as DATE) = CAST(CreatedDate  AS DATE)) OR (CAST(CreatedDate as DATE) = CAST(@EndDate  as DATE))
								THEN 
										0
								ELSE 
										1
								END AS IsModified
						 ,AccountManagerID
						 ,AccountManager
						 ,TeamLead
						 ,TeamLeadID
						 ,TotalResources
						 ,PresentResources
						 ,ServiceDeliveryManagerName
						 ,ServiceDeliveryManagerID
			 FROM TempRequirementPerformance 
			  Where (CAST(CreatedDate as DATE) = CAST(@EndDate  as DATE) 
				OR CAST(ModifiedDate as DATE) = CAST(@EndDate as DATE))
			
				

			 ;With A As (SELECT 1 as s, SUM(SUBMISSION) PRSUB, count(RequirementID) PRReq , Sum(PositionsOpened) AS Positions, Sum(Slots) as Slots from TempRequirementPerformance Where CAST(CreatedDate as DATE) = CAST(@StartDate  as DATE)),
					B AS (SELECT 1 as s,SUM(SUBMISSION) OPSUB, count(RequirementID) OPReq from TempRequirementPerformance),
					X AS (Select Distinct 1 as s, isnull(TeamLead, AccountManager) TeamLead, TotalResources, PresentResources  from TempRequirementPerformance )

					
			Insert into TempRequirementPerformanceSummary
					   (TeamLead,
					   PRSubmission,
					   PRRequirements,
					   PRPositions,
					   PRSlots,
					   OPSubmission,
					   OPRequirements,
					   TotalResources,
					   PresentResources,
					   DailySubAverageRequired,
					   DailySubmissionActualAverage)
			 Select A.TeamLead, 
					ISNULL(B.TotalSubmission,0) as PRSubmission, 
					ISNULL(B.TotalRequirements,0) as PRRequirements,
					ISNULL(B.Positions,0) as PRPositions,
					ISNULL(B.Slots,0) AS PRSlots,
					C.TotalSubmission as OPSubmission,
					C.TotalRequirements as OPRequirements,
					C.TotalResources,
					C.PresentResources,
					(C.PresentResources * 2) as [DailySubAverageRequired],
					--CONVERT(decimal(4,2), (C.TotalSubmission / (Case When C.PresentResources > 0 then C.PresentResources Else 1 End)))
					CONVERT(DECIMAL(5,2),CONVERT(DECIMAL(5,2),C.TotalSubmission) / CONVERT(DECIMAL(5,2),(Case When C.PresentResources > 0 then C.PresentResources Else 1 End)))  as [DailySubmissionActualAverage]


				FROM ( Select distinct ISNULL(TeamLeadId,AccountManagerID) TeamLeadId , isnull(TeamLead, AccountManager) TeamLead from TempRequirementPerformance )A
						 LEFT OUTER JOIN
						(	
						SELECT   ISNULL(TeamLeadId,AccountManagerID) TeamLeadId ,   TotalResources, PresentResources, Count(RequirementID) AS TotalRequirements, SUM(Submission) AS TotalSubmission  
								,Sum(PositionsOpened) AS Positions, Sum(Slots) as Slots
								FROM TempRequirementPerformance WHERE CAST(CreatedDate as DATE) = CAST(@StartDate  as DATE) 
						Group by ISNULL(TeamLeadId,AccountManagerID)   ,   TotalResources, PresentResources 
						)B ON A.TeamLeadId = B.TeamLeadId
						LEFT OUTER JOIN 
						(
						SELECT  ISNULL(TeamLeadId,AccountManagerID) TeamLeadId , 
								Count(RequirementID) AS TotalRequirements, SUM(Submission) AS TotalSubmission  
								,TotalResources, PresentResources
								FROM TempRequirementPerformance  
						Group by ISNULL(TeamLeadId,AccountManagerID), TotalResources, PresentResources 
						) C ON C.TeamLeadId = A.TeamLeadId
				
				--UNION ALL
		 
				--Select  'Total :' as TeamLead,
				-- A.PRSUB PRSubmission, A.PRReq PRRequirements, A.Positions PRPositions, 
				--	A.Slots PRSlots,B.OPSUB OPSubmission, B.OPReq OPRequirements, Sum(x.TotalResources) TotalResources, sum(x.PresentResources) PresentResources, 0 as [Daily Sub average required],0 as [Daily submission actual average]
				--	from A inner join B on A.s = B.s 
				--	Inner join X on X.s = A.s 
				-- Group  by A.PRSUB  , A.PRReq  , A.Positions  , 
				--	A.Slots  ,B.OPSUB  , B.OPReq    
				 
				 Select * from TempRequirementPerformance
				 Select * from TempRequirementPerformance24hrs
				 Select * from TempRequirementPerformanceSummary

				 exec Beta_Usp_Service_OverallPerformanceDailySummary_Body @Startdate,@Enddate
				 
				 			
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		IF (@@ERROR<>0)
		BEGIN 
			EXEC uspErrorHandling
		End	
	END CATCH;
END

GO
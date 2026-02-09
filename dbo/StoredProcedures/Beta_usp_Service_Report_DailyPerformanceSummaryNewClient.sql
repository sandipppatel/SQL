


CREATE PROCEDURE [dbo].[Beta_usp_Service_Report_DailyPerformanceSummaryNewClient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-SEPT-2023
	-- Description	: Summary of Daily Performance Summary Client Report CAB ID : 9893
	--Parameters	: Exec [Beta_usp_Service_Report_DailyPerformanceSummaryNewClient] '02/01/2022', '02/28/2022',1
	-- =============================================
	@StartDate DATETIME = NULL  --'2016-11-21 00:00:00.000'
	,@EndDate DATETIME = NULL --'2016-11-21 00:00:00.000'
	,@CompanyID TINYINT = 1
AS
BEGIN
	BEGIN TRY
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
			SET NOCOUNT ON;

			--DECLARE @Inhouse INT =0
			DECLARE @InHouseClientID INT=110
		
			--SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			--	inner join UserPermission UM WITH(NOLOCK)
			--		ON UM.PermissionID=P.PermissionID 
			--WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID


		DECLARE @SD datetime
		DECLARE @ED datetime

		SET @SD=@StartDate
		SEt @ED=@EndDate

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate =  DATEADD(DD, - 1, GETDATE())  
		END;

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()  
		END;
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)	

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
			Select distinct S.RequirementID FROM  RequirementMaster S WITH(NOLOCK) 
			INNER JOIN RequirementDates RDS WITH(NOLOCK) ON S.RequirementID=RDS.RequirementID
			INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S.ClientID
			WHERE   CAST(ISNULL( RDS.CreatedDate,S.CreatedDate) as DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
					AND S.CompanyID = @CompanyID AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
			UNION 
			Select distinct S.RequirementID FROM  Selection S WITH(NOLOCK) 
				INNER JOIN MultipleSelection MS WITH (NOLOCK) on s.SelectionID = ms.SelectionID
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN RequirementMaster S1 WITH (NOLOCK) ON S1.RequirementID = S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S1.ClientID
				WHERE   CAST( MS.ActionTakenDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
					AND MS.CompanyID = @CompanyID
					AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
			 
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
				INNER JOIN RequirementMaster S2 WITH (NOLOCK) ON S2.RequirementID = S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S2.ClientID
				WHERE SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND ((CAST( ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
										BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
							)																			
						OR
							(CAST( OAM.CreatedDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)))
					AND MS.CompanyID = @CompanyID
					AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
					
			UNION 		
			Select distinct S.RequirementID FROM InterviewMaster IM WITH (NOLOCK)
				INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
				INNER JOIN RequirementMaster S3 WITH (NOLOCK) ON S3.RequirementID = S.RequirementID
				INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = S3.ClientID
				WHERE 
				 SS.ActionID >=  5 and MS.ActionTaken = 5
							and SS.ActionID not IN (8,9,10)
				and CAST( IM.InterviewDateTime AS DATE) 
								BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
				AND MS.CompanyID = @CompanyID
				AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)


		

			Insert into TempRequirementPerformance(
			RequirementID,Assessment,Prospective,ReadyToSubmit,Submission,Shortlisted,Interview,OfferReceived,OfferAccepted,NotSubmitted,Rejected,Withdraw,Concluded,Hired
			,RequirementCode,CityName,StateName,RegionName,ClientName,JobTitleText,CategoryName,BillRate,BillRateType,PayRate,StatusName
			,PositionsOpened,Slots,TotalPS,CreatedDate,CreatedTime,ModifiedDate,ModifiedTime,AccountManagerID,AccountManager,TeamLead,TeamLeadID
			,TotalResources,PresentResources,CompanyID,DailySubAverageRequired			
			,ClubName,PriorityCategoryName,ReqPriority
			,ServiceDeliveryManagerName
			,ServiceDeliveryManagerID
			,InBox
			,OutBox
			,Calls
			,VoiceCalls
			,BusinessDevelopmentManager
			,IndustryLevel
			,ClientPortalName
			,ClientContactName
			,ClientCategory
			)
				SELECT RM.RequirementID,
					Assessment = (SELECT COUNT(MS.ActionTaken)
										FROM MultipleSelection MS WITH (NOLOCK)
										INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
										INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
										INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
										WHERE MS.ActionTaken = 1
											AND CAST( MS.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022
											AND S.RequirementID = TM.RequirementID
											AND MS.CompanyID = @CompanyID
										)
					,Prospective = (SELECT COUNT(1)
										FROM VW_Prospective vp WITH(NOLOCK)
										WHERE 
											 CAST( vp.ActionTakenDate AS DATE)
												 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022		 
											AND vp.RequirementID = TM.RequirementID
											
										)			
										
					, ReadyToSubmit  = (SELECT  
					 Count(1)
					FROM VW_Submission vs WITH(NOLOCK)	WHERE 
											 CAST( vs.ActionTakenDate AS DATE)
												 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022		 
											AND vs.RequirementID = TM.RequirementID 
											AND SubmissionStatus = 1 )
										
												
					--,ReadyToSubmit = (SELECT COUNT(1)
					--							FROM VW_Submission vs WITH(NOLOCK)			
											
					--						WHERE
					--							 CAST( vs.ActionTakenDate AS DATE)
					--								 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022		 
					--						AND vp.RequirementID = TM.RequirementID
					--						AND vs.S
					--					)			
					,Submission = (SELECT  
					 Count(1)
					FROM VW_Submission vsu WITH(NOLOCK)	WHERE 
											 CAST( vsu.ActionTakenDate AS DATE)
												 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) -- change done -- 21 july 2022		 
											AND vsu.RequirementID = TM.RequirementID 
											AND SubmissionStatus = 2 )
					 ,Shortlisted = (SELECT count(1)
										FROM VW_Shortlist vsh WITH(NOLOCK)	WHERE 
											 CAST( vsh.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)	-- change done -- 21 july 2022
											AND vsh.RequirementID = TM.RequirementID
											
									)	
					 ,Interview =  (SELECT COUNT(1)
									FROM VW_Interview vi WITH(NOLOCK)
											WHERE CAST( vi.InterviewDateTime AS DATE) 
													BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)	-- change done -- 21 july 2022	 
										AND vi.RequirementID = TM.RequirementID
										
									)
					 ,[OfferReceived] = ( SELECT count(1)
										FROM VW_OfferReceived vo WITH(NOLOCK)
											
										WHERE 
											 CAST( vo.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)	-- change done -- 21 july 2022	 
											AND vo.RequirementID = TM.RequirementID
											)
											
					 
					 ,[OfferAccepted] = ( Select Count(1) from 
						(Select voa.SelectionID as a 
						FROM VW_OfferAccepted voa WITH (NOLOCK)
						INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = voa.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						
								WHERE 
									 CAST( ISNULL(E.EmploymentStartDate, voa.OfferAcceptedStartDate) AS DATE) 
									 BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
									AND voa.HiringStatusID = 2
									AND  voa.RequirementID = RM.RequirementID -- change done -- 21 july
							UNION
							Select voab.SelectionID as a FROM
								VW_OfferAccepted voab WITH (NOLOCK)
								INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = voab.OfferAcceptedTXNID
								LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
								LEFT JOIN Employment E WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						
								WHERE 
									 CAST( ISNULL(E.EmploymentStartDate, voab.OfferAcceptedStartDate) AS DATE) 
									  BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
									AND voab.HiringStatusID = 1
									AND  voab.RequirementID = RM.RequirementID) as xx -- change done -- 21 july
					 )
					 ,[NotSubmitted] = ( SELECT count(1)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.NotSubmittedMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE CAST( MS.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
											AND S.RequirementID = tm.RequirementID
											AND SS.ActionID >=  8 and MS.ActionTaken = 8
											AND S.CompanyID = @CompanyID
											)
					 ,[Rejected] = ( SELECT count(1)
										FROM VW_Rejection vrj WITH (NOLOCK)
										WHERE CAST( vrj.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
											AND vrj.RequirementID = tm.RequirementID -- change done -- 21 july
											
											)
					 ,[Withdraw] = ( SELECT count(1)
										FROM dbo.Selection AS S WITH (NOLOCK)
											INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
											INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
											INNER JOIN DBO.WithdrawMaster AS ORT WITH(NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
											INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID
										WHERE CAST( MS.ActionTakenDate AS DATE) 
												BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
											AND S.RequirementID = tm.RequirementID
											AND SS.ActionID >=  10 and MS.ActionTaken = 10
											AND S.CompanyID = @CompanyID 
											)
					,[Concluded] = ( SELECT count(1)
								FROM VW_Concluded vc WITH (NOLOCK)
								WHERE vc.ForCurrentAction = 7
                                    AND vc.actionTaken = 7
                                    AND vc.EmploymentProjectStatusMasterID NOT IN (1,10,11)
                                    AND CAST(isnull(vc.EmploymentStartDate, vc.OfferAcceptedStartDate) AS DATE) 
										BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
									AND  vc.RequirementID = RM.RequirementID -- nEed to verify -- change done -- 21 july
									
											)
					,[Hired] = ( SELECT count(1) FROM
								VW_Hired vh WITH (NOLOCK)
								WHERE 
                                     CAST(vh.ActionTakenDate AS DATE) 
										BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
									AND vh.RequirementID = RM.RequirementID -- change done -- 21 july
									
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
					,CreatedDate=Convert(varchar,RM.CreatedDate,101)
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
							Where CAST(UA.InTime as DATE) = CAST(@StartDate AS date)
							AND Exists (Select 1  from UserReportAuthority  URA
								inner join UserMaster UM  WITH(NOLOCK) ON UM.UserID = URA.UserID   
								Where IsActive = 1 AND  
								URA.UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID)))
						--(Select COUNT(1) from UserAttendance UA WITH(NOLOCK) 
						--	Where CAST(UA.InTime as DATE) = CAST(@StartDate AS date)
						--	AND Exists (Select UserID  from UserReportAuthority WITH(NOLOCK) Where UserID = UA.UserID AND ParentUserID = ISNULL(UTL.UserID,UAM.UserID))) 
						--INTO TempRequirementPerformance
						,1 as CompanyID
						,DailySubAverageRequired =  (SELECT isnull(SUM(x.cc),0) FROM ( Select SUM(UserGoal.TotalSubmissionGoals) as  cc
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
					,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate	THEN 'New Reqs'	ELSE 'Old Reqs' END as ReqPriority
					,sdmUser.DisplayUserName
					,sdmUser.UserID
					,InBox=( SELECT COUNT(0)
                 FROM [vw_EmailReceiveFromSvcRequirement] WITH (NOLOCK)
                 WHERE RequirementID = tm.RequirementID
				 ),
				 OuBox=(Select DISTINCT Count(ECT.EmailToCandidateTxnID) as OutBoxCount from EmailToCandidate EC WITH(NOLOCK)  
				LEFT JOIN EmailToCandidateTxn ECT WITH(NOLOCK) ON EC.EmailToCandidateID=ECT.EmailToCandidateID
				WHERE RequirementID = tm.RequirementID
				
				),
				Calls=(SELECT COUNT(1) AS Counts                        
                 FROM CallConversation CC WITH (NOLOCK)
                      INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
					WHERE CCCT.RequirementID=tm.requirementID


					AND  TemplateID NOT IN(12,19)
					),
				VoiceCalls=(SELECT COUNT(1) AS Counts                        
                 FROM CallConversation CC WITH (NOLOCK)
                      INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
					WHERE CCCT.RequirementID=tm.requirementID
					AND  TemplateID  IN(12,19))
				,bdmUser.DisplayUserName
				,CM.IndustryLevel
				,ISNULL(MSP.MSPName,'') as ClientPortalName
				,VMSManager=CCT.ClientContactName
				,RCD.RequirementClientCategory AS ClientCategory
			FROM #TRequirementIDs TM
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
					LEFT JOIN RequirementUserTxn rmTxn WITH(NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
					LEFT OUTER JOIN UserMaster UAM WITH(NOLOCK) ON UAM.UserID = rmTxn.AccountManager
					LEFT OUTER JOIN UserMaster UTL WITH(NOLOCK) ON UTL.UserID= rmTxn.TeamLead
					LEFT OUTER JOIN UserMaster sdmUser WITH(NOLOCK) ON sdmUser.UserID= rmTxn.SDMID
					LEFT OUTER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
					LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
					LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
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
					LEFT OUTER JOIN RequirementBusinessDevelopmentManagerUserTxn BDM WITH(NOLOCK) ON BDM.RequirementID = RM.RequirementID
					LEFT OUTER JOIN UserMaster bdmUser WITH(NOLOCK) ON bdmUser.UserID= BDM.BDMUserID

					LEFT JOIN ClientPortalMaster CientPortal  WITH(NOLOCK) ON CientPortal.ClientPortalID=CM.ClientPortalID				  
					LEFT JOIN RequirementVMSManager RVM  WITH(NOLOCK) ON RVM.RequirementID=RM.RequirementID
				    LEFT JOIN ClientContactTxn CCT  WITH(NOLOCK) ON CCT.ClientContactTxnID=RVM.ClientContactTxnID
					LEFT JOIN RequirementCategoryDetail RCD WITH (NOLOCK) ON RCD.RequirementID = RM.RequirementID
					LEFT JOIN MSPMaster MSP WITH(NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID
					--WHERE RM.ClientID <> @InHouseClientID 
					--and --UTL.UserID is not null				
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
						 ,DailySubAverageRequired
						 ,ClubName
						 ,PriorityCategoryName
						 ,ReqPriority
						 ,ServiceDeliveryManagerName
						 ,ServiceDeliveryManagerID
						 ,InBox
						 ,OutBox
						 ,Calls
						 ,VoiceCalls
						 ,Concluded
						 ,Hired
						 ,BusinessDevelopmentManager
						 ,IndustryLevel
						 ,ClientPortalName
						 ,ClientContactName
						 ,ClientCategory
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
						 ,DailySubAverageRequired
						 ,ClubName
						 ,PriorityCategoryName
						 ,ReqPriority
						 ,ServiceDeliveryManagerName
						 ,ServiceDeliveryManagerID
						 ,InBox
						 ,OutBox
						 ,Calls
						 ,VoiceCalls
						 ,Concluded
						 ,Hired
						 ,BusinessDevelopmentManager
						 ,IndustryLevel
						 ,ClientPortalName
						 ,ClientContactName
						 ,ClientCategory
					 FROM TempRequirementPerformance 
					  Where (CAST(CreatedDate as DATE) = CAST(@EndDate  as DATE) 
						OR CAST(ModifiedDate as DATE) = CAST(@EndDate as DATE))
						AND CompanyID = @CompanyID
			
				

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
					PRSubmission=sum(ISNULL(B.TotalSubmission,0)), 
					PRRequirements=SUM(ISNULL(B.TotalRequirements,0)),
					PRPositions=SUM(ISNULL(B.Positions,0)),
					PRSlots=SUM(ISNULL(B.Slots,0)) ,
					OPSubmission=SUM(C.TotalSubmission) ,
					OPRequirements=SUM(C.TotalRequirements),
					TotalResources=SUM(C.TotalResources),
					PresentResources=SUM(C.PresentResources),
					DailySubAverageRequired=SUM((C.PresentResources * 2))
					,DailySubmissionActualAverage=SUM(CONVERT(DECIMAL(8,2),CONVERT(DECIMAL(5,2),C.TotalSubmission) / CONVERT(DECIMAL(8,2),(Case When C.PresentResources > 0 then C.PresentResources Else 1 End))))


				FROM ( Select distinct ISNULL(ServiceDeliveryManagerID,0) TeamLeadId 
						,isnull(ServiceDeliveryManagerName, 'Not Assign') TeamLead 
						from TempRequirementPerformance 
					) A
					LEFT OUTER JOIN
						(	
						SELECT   ISNULL(ServiceDeliveryManagerID,0) TeamLeadId
							,TotalResources
							,PresentResources
							,Count(RequirementID) AS TotalRequirements
							,SUM(Submission) AS TotalSubmission  
							,Sum(PositionsOpened) AS Positions
							,Sum(Slots) as Slots
						FROM TempRequirementPerformance WHERE CAST(CreatedDate as DATE) = CAST(getdate()-1  as DATE) 
						Group by ISNULL(ServiceDeliveryManagerID,0)
						,TotalResources
						,PresentResources 
					)B ON A.TeamLeadId = B.TeamLeadId
					LEFT OUTER JOIN 
						(
						SELECT  ISNULL(ServiceDeliveryManagerID,0) TeamLeadId , 
								Count(RequirementID) AS TotalRequirements, SUM(Submission) AS TotalSubmission  
								,TotalResources, PresentResources
								FROM TempRequirementPerformance  
						Group by ISNULL(ServiceDeliveryManagerID,0), TotalResources, PresentResources 
						) C ON C.TeamLeadId = A.TeamLeadId
				
					group by TeamLead
			 --Select A.TeamLead, 
				--	ISNULL(B.TotalSubmission,0) as PRSubmission, 
				--	ISNULL(B.TotalRequirements,0) as PRRequirements,
				--	ISNULL(B.Positions,0) as PRPositions,
				--	ISNULL(B.Slots,0) AS PRSlots,
				--	C.TotalSubmission as OPSubmission,
				--	C.TotalRequirements as OPRequirements,
				--	C.TotalResources,
				--	C.PresentResources,
				--	(C.PresentResources * 2) as [DailySubAverageRequired],
				--	--CONVERT(decimal(4,2), (C.TotalSubmission / (Case When C.PresentResources > 0 then C.PresentResources Else 1 End)))
				--	CONVERT(DECIMAL(8,2),CONVERT(DECIMAL(5,2),C.TotalSubmission) / CONVERT(DECIMAL(8,2),(Case When C.PresentResources > 0 then C.PresentResources Else 1 End)))  as [DailySubmissionActualAverage]


				--FROM ( Select distinct ISNULL(TeamLeadId,AccountManagerID) TeamLeadId , isnull(TeamLead, AccountManager) TeamLead from TempRequirementPerformance )A
				--		 LEFT OUTER JOIN
				--		(	
				--		SELECT   ISNULL(TeamLeadId,AccountManagerID) TeamLeadId ,   TotalResources, PresentResources, Count(RequirementID) AS TotalRequirements, SUM(Submission) AS TotalSubmission  
				--				,Sum(PositionsOpened) AS Positions, Sum(Slots) as Slots
				--				FROM TempRequirementPerformance WHERE CAST(CreatedDate as DATE) = CAST(@StartDate  as DATE) 
				--		Group by ISNULL(TeamLeadId,AccountManagerID)   ,   TotalResources, PresentResources 
				--		)B ON A.TeamLeadId = B.TeamLeadId
				--		LEFT OUTER JOIN 
				--		(
				--		SELECT  ISNULL(TeamLeadId,AccountManagerID) TeamLeadId , 
				--				Count(RequirementID) AS TotalRequirements, SUM(Submission) AS TotalSubmission  
				--				,TotalResources, PresentResources
				--				FROM TempRequirementPerformance  
				--		Group by ISNULL(TeamLeadId,AccountManagerID), TotalResources, PresentResources 
				--		) C ON C.TeamLeadId = A.TeamLeadId
				
				
				 
				 Select * from TempRequirementPerformance
				 Select * from TempRequirementPerformance24hrs
				 Select * from TempRequirementPerformanceSummary


				
				  exec Beta_Usp_Service_DailyPerformanceSummary_Body_NewClient @StartDate,@EndDate
				 --exec Usp_Service_OverallPerformanceSummary_Body @StartDate,@EndDate
				 
				 			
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


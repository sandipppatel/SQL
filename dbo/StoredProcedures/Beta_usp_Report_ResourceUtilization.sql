CREATE PROCEDURE [Beta_usp_Report_ResourceUtilization]
/*
Author: Sandip Patel.
Created On : 05 Oct 2020
Decription : 
exec Beta_usp_Report_ResourceUtilization '11/14/2017'
DECLARE @StartDate DATETIME= '2020-10-01';
*/
@StartDate DATETIME = NULL
AS
     BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;

			 DECLARE @EndDate datetime=GETDATE()
			 SET @EndDate = @StartDate;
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




             ----------Active Head Count --------------------------------------------------------------------
             IF OBJECT_ID('Tempdb.dbo.#AHDCnt') IS NOT NULL
                 BEGIN
                     DROP TABLE #AHDCnt;
                 END;
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(SubUser.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TL,
             SubUser.UserID,
             SubUser.RoleID,
             CASE
                 WHEN SubUser.RoleID = 15
                 THEN 'TTR'
                 WHEN SubUser.RoleID = 36
                 THEN 'JTR'
                 WHEN SubUser.RoleID = 8
                 THEN 'TR'
                 WHEN SubUser.RoleID = 35
                 THEN 'STR'
                 WHEN SubUser.RoleID = 13
                 THEN 'ATL'
                 WHEN SubUser.RoleID = 14
                 THEN 'TL'
                 WHEN SubUser.RoleID = 28
                 THEN 'ASDM'
             END AS RoleName,
             COUNT(1) Total
             INTO #AHDCnt
             FROM Selection S WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                  LEFT JOIN
             (
                 SELECT UM1.UserID,
                        RoleID,
                        S1.SelectionID
                 FROM Selection S1 WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
                      INNER JOIN UserMaster UM1 WITH (NOLOCK) ON UM1.UserID = MS1.USerID
                 WHERE MS1.ActionTaken = 3 
                 --AND UM.RoleID in (8,13,15,35,36)
             ) AS SubUser ON SubUser.SelectionID = S.SelectionID
             --INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = SubUser.USerID
             WHERE SS.CompanyID = 1
                   AND SS.ActionID = 7
                   AND MS.ActionTaken = 7
                   AND CL.ClientID <> 110
                   AND ClientAccountTypeID = 1
                   AND (HSM.HiringStatusID = 2
                        AND EmploymentProjectStatusMasterID IN(1, 10, 11))
             --AND UM.RoleID in (8,13,15,35,36)
             --
             GROUP BY SubUser.UserID,
                      SubUser.RoleID; 



             -----------New Req Assing-------------------------------------------------------------------------
             IF OBJECT_ID('Tempdb.dbo.#NewReqAssing') IS NOT NULL
                 BEGIN
                     DROP TABLE #NewReqAssing;
                 END;
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(UM.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TLName,
             UM.UserID,
             UM.RoleID,
             CASE
                 WHEN UM.RoleID = 15
                 THEN 'TTR'
                 WHEN UM.RoleID = 36
                 THEN 'JTR'
                 WHEN UM.RoleID = 8
                 THEN 'TR'
                 WHEN UM.RoleID = 35
                 THEN 'STR'
                 WHEN UM.RoleID = 13
                 THEN 'ATL'
                --WHEN UM.RoleID = 14 THEN 'TL'
                --WHEN UM.RoleID = 28 THEN 'ASDM'
             END AS RoleName,
             COUNT(1) AS TotalNewReqAssing
             INTO #NewReqAssing
             FROM UserMaster UM WITH (NOLOCK)
                  INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON UM.UserID = RAT.UserID
             WHERE CAST(RequirementAssignDate AS DATE) = CAST(@StartDate AS DATE)
                   AND UM.LocationID IN(2, 3)
                  AND UM.IsActive = 1 
             --AND UM.RoleID in (8,13,15,35,36) 
             GROUP BY UM.UserID,
                      UM.RoleID; 


             ----------Submission Goal-----------------------------------------------------------------------------

             IF OBJECT_ID('Tempdb.dbo.#SubGoal') IS NOT NULL
                 BEGIN
                     DROP TABLE #SubGoal;
                 END;
             DECLARE @NumberOfDays INT= 0
             SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(UM.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TLName,
             UM.UserID,
             UM.RoleID,
             CASE
                 WHEN UM.RoleID = 15
                 THEN 'TTR'
                 WHEN UM.RoleID = 36
                 THEN 'JTR'
                 WHEN UM.RoleID = 8
                 THEN 'TR'
                 WHEN UM.RoleID = 35
                 THEN 'STR'
                 WHEN UM.RoleID = 13
                 THEN 'ATL'
                --WHEN UM.RoleID = 14 THEN 'TL'
                --WHEN UM.RoleID = 28 THEN 'ASDM'
             END AS RoleName,
             SubmissionGoal = UserGoal.TotalSubmissionGoals
             INTO #SubGoal
             FROM UserMaster UM WITH (NOLOCK)
			 LEFT JOIN(
						Select UserID
						,TotalSubmissionGoals=SubmissionGoal
						,TotalInterviewGoals=InterviewGoal
						,TotalHiresGoals=HiresGoal  
						,TotalGPGoal=GPGoal  
					FROM @DateWiseGoals	
												 )UserGoal On UserGoal.UserID=um.UserID
                  LEFT JOIN
             (
                 SELECT MIN(UserActiveFromDate) UserActiveFromDate,
                        UAF.UserID
                 FROM UserActiveFrom UAF WITH (NOLOCK)
                 GROUP BY UAF.UserID
             ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID
             WHERE UM.LocationID IN(2, 3)
                  AND UM.IsActive = 1
                  AND UM.RoleID IN(8, 13, 15, 35, 36);

	
             -------------Submission--------------------------------------------------------------------------------------------------------------
             IF OBJECT_ID('Tempdb.dbo.#ACSubCnt') IS NOT NULL
                 BEGIN
                     DROP TABLE #ACSubCnt;
                 END;
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(UM.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TL,
             UM.UserID,
             UM.RoleID,
             CASE
                 WHEN UM.RoleID = 15
                 THEN 'TTR'
                 WHEN UM.RoleID = 36
                 THEN 'JTR'
                 WHEN UM.RoleID = 8
                 THEN 'TR'
                 WHEN UM.RoleID = 35
                 THEN 'STR'
                 WHEN UM.RoleID = 13
                 THEN 'ATL'
                 WHEN UM.RoleID = 14
                 THEN 'TL'
                 WHEN UM.RoleID = 28
                 THEN 'ASDM'
             END AS RoleName,
             COUNT(1) Total
             INTO #ACSubCnt
             FROM MultipleSelection AS MS WITH (NOLOCK)
                  INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                  INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
             WHERE Ms.CompanyID = 1
                   AND MS.ActionTaken = 3
                   AND SM.SubmissionStatus = 2
                   AND SS.ActionID >= 3
                   AND CAST(MS.ActionTakenDate AS DATE) = CAST(@StartDate AS DATE)
             GROUP BY UM.UserID,
                      UM.RoleID; 


             ----Select * from #ACSubCnt
             --------------------Previous day action calculation----------------------------------------
             DECLARE @PStartDate DATETIME= DATEADD(DAY, -1, @StartDate);

             -----------Previous Day Req Assing-------------------------------------------------------------------------
             IF OBJECT_ID('Tempdb.dbo.#PNewReqAssing') IS NOT NULL
                 BEGIN
                     DROP TABLE #PNewReqAssing;
                 END;
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(UM.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TLName,
             UM.UserID,
             UM.RoleID,
             CASE
                 WHEN UM.RoleID = 15
                 THEN 'TTR'
                 WHEN UM.RoleID = 36
                 THEN 'JTR'
                 WHEN UM.RoleID = 8
                 THEN 'TR'
                 WHEN UM.RoleID = 35
                 THEN 'STR'
                 WHEN UM.RoleID = 13
                 THEN 'ATL'
                --WHEN UM.RoleID = 14 THEN 'TL'
                --WHEN UM.RoleID = 28 THEN 'ASDM'
             END AS RoleName,
             COUNT(1) AS TotalNewReqAssing
             INTO #PNewReqAssing
             FROM UserMaster UM WITH (NOLOCK)
                  INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON UM.UserID = RAT.UserID
             WHERE CAST(RequirementAssignDate AS DATE) = CAST(@PStartDate AS DATE)
                   AND UM.LocationID IN(2, 3)
                  AND UM.IsActive = 1 
             --AND UM.RoleID in (8,13,15,35,36) 
             GROUP BY UM.UserID,
                      UM.RoleID; 


 

	
             -------------Previous day Actual Submission--------------------------------------------------------------------------------------------------------------
             IF OBJECT_ID('Tempdb.dbo.#PACSubCnt') IS NOT NULL
                 BEGIN
                     DROP TABLE #PACSubCnt;
                 END;
             SELECT
             (
                 SELECT TOP 1 UserName
                 FROM UDF_Get_UserUpperLevelAuthorityList(UM.UserID) x
                 WHERE X.RoleID IN(14, 28)
                 ORDER BY x.RoleID ASC
             ) AS TL,
             UM.UserID,
             UM.RoleID,
             CASE
                 WHEN UM.RoleID = 15
                 THEN 'TTR'
                 WHEN UM.RoleID = 36
                 THEN 'JTR'
                 WHEN UM.RoleID = 8
                 THEN 'TR'
                 WHEN UM.RoleID = 35
                 THEN 'STR'
                 WHEN UM.RoleID = 13
                 THEN 'ATL'
                 WHEN UM.RoleID = 14
                 THEN 'TL'
                 WHEN UM.RoleID = 28
                 THEN 'ASDM'
             END AS RoleName,
             COUNT(1) Total
             INTO #PACSubCnt
             FROM MultipleSelection AS MS WITH (NOLOCK)
                  INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                  INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
             WHERE Ms.CompanyID = 1
                   AND MS.ActionTaken = 3
                   AND SM.SubmissionStatus = 2
                   AND SS.ActionID >= 3
                   AND CAST(MS.ActionTakenDate AS DATE) = CAST(@PStartDate AS DATE)
             GROUP BY UM.UserID,
                      UM.RoleID;

             SELECT @StartDate AS [Date],
				SubmissionGoal.TLName,
                    ActiveHDCount.TTR,
                    ActiveHDCount.JTR,
                    ActiveHDCount.TR,
                    ActiveHDCount.[STR],
                    ActiveHDCount.ATL,
                    
                    NewReqAssing.TotalNewReqCnt AS TotalAssignRequirement,
                    NewReqAssing.TTR	AS	AssignTTR,
                    NewReqAssing.JTR	AS AssignJTR, 
                    NewReqAssing.TR	AS	AssignTR,
                    NewReqAssing.[STR]  AS AssignSTR,
                    NewReqAssing.ATL	AS AssignATL,

                    SubmissionGoal.TTR	AS SubmissionGoalTTR,
                    SubmissionGoal.JTR	AS SubmissionGoalJTR,
                    SubmissionGoal.TR	AS SubmissionGoalTR,
                    SubmissionGoal.[STR] AS SubmissionGoalSTR,
                    SubmissionGoal.ATL	AS SubmissionGoalATL,

                    ISNULL(ActualSubmission.TTR  , 0.00)   AS ActualSubmissionTTR,
                    ISNULL(ActualSubmission.JTR  , 0.00)   AS ActualSubmissionJTR,
                    ISNULL(ActualSubmission.TR	 , 0.00)    AS  ActualSubmissionTR,
                    ISNULL(ActualSubmission.[STR] , 0.00)  AS ActualSubmissionSTR,
                    ISNULL(ActualSubmission.ATL , 0.00)   AS ActualSubmissionATL

                    --@PStartDate AS [ReviousDate],
                    --PNewReqAssing.TotalNewReqCnt,
                    --PNewReqAssing.TTR,
                    --PNewReqAssing.JTR,
                    --PNewReqAssing.TR,
                    --PNewReqAssing.[STR],
                    --PNewReqAssing.ATL,
                    --SubmissionGoal.TTR,
                    --SubmissionGoal.JTR,
                    --SubmissionGoal.TR,
                    --SubmissionGoal.[STR],
                    --SubmissionGoal.ATL,
                    --PActualSubmission.TTR,
                    --PActualSubmission.JTR,
                    --PActualSubmission.TR,
                    --PActualSubmission.[STR],
                    --PActualSubmission.ATL
             FROM
             (
                 -- Submiission Goal
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL]
                 FROM
                 (
                     SELECT TLName,
                            RoleName,
                            SubmissionGoal
                     FROM #SubGoal
                     WHERE TLName IS NOT NULL
                 ) s PIVOT(AVG(SubmissionGoal) FOR RoleName IN([TTR],
                                                               [JTR],
                                                               [TR],
                                                               [STR],
                                                               [ATL])) AS sq1
             ) SubmissionGoal
             LEFT JOIN
             (
                 -- Active Head Count 
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL]
                 FROM
                 (
                     SELECT TL TLName,
                            RoleName,
                            Total
                     FROM #AHDCnt
                     WHERE TL IS NOT NULL
                 ) s PIVOT(MAX(Total) FOR RoleName IN([TTR],
                                                      [JTR],
                                                      [TR],
                                                      [STR],
                                                      [ATL])) AS sq1
             ) ActiveHDCount ON ActiveHDCount.TLName = SubmissionGoal.TLName
             LEFT JOIN
             (
                 -- New Req Assing
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL],
                 (
                     SELECT SUM(TotalNewReqAssing)
                     FROM #NewReqAssing t
                     WHERE t.TLName = sq1.TLName
                     GROUP BY t.TLName
                 ) AS TotalNewReqCnt
                 FROM
                 (
                     SELECT TLName,
                            RoleName,
                            TotalNewReqAssing
                     FROM #NewReqAssing
                     WHERE TLName IS NOT NULL
                 ) s PIVOT(SUM(TotalNewReqAssing) FOR RoleName IN([TTR],
                                                                  [JTR],
                                                                  [TR],
                                                                  [STR],
                                                                  [ATL])) AS sq1
             ) NewReqAssing ON NewReqAssing.TLName = SubmissionGoal.TLName
             LEFT JOIN 
             ( 
                 -- Actual Submission
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL]
                 FROM
                 (
                     SELECT TL TLName,
                            RoleName,
                            Total
                     FROM #ACSubCnt
                     WHERE TL IS NOT NULL
                 ) s PIVOT(MAX(Total) FOR RoleName IN([TTR],
                                                      [JTR],
                                                      [TR],
                                                      [STR],
                                                      [ATL])) AS sq1
             ) ActualSubmission ON ActualSubmission.TLName = SubmissionGoal.TLName
             LEFT JOIN
             (
                 -- Previous day Req Assing
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL],
                 (
                     SELECT SUM(TotalNewReqAssing)
                     FROM #PNewReqAssing t
                     WHERE t.TLName = sq1.TLName
                     GROUP BY t.TLName
                 ) AS TotalNewReqCnt
                 FROM
                 (
                     SELECT TLName,
                            RoleName,
                            TotalNewReqAssing
                     FROM #PNewReqAssing
                     WHERE TLName IS NOT NULL
                 ) s PIVOT(SUM(TotalNewReqAssing) FOR RoleName IN([TTR],
                                                                  [JTR],
                                                                  [TR],
                                                                  [STR],
                                                                  [ATL])) AS sq1
             ) PNewReqAssing ON PNewReqAssing.TLName = SubmissionGoal.TLName
             LEFT JOIN
             ( 
                 -- Previous day Actual Submission
                 SELECT TLName,
                        CAST(ISNULL([TTR], 0) AS DECIMAL(5, 2)) [TTR],
                        CAST(ISNULL([JTR], 0) AS DECIMAL(5, 2)) [JTR],
                        CAST(ISNULL([TR], 0) AS DECIMAL(5, 2)) [TR],
                        CAST(ISNULL([STR], 0) AS DECIMAL(5, 2)) [STR],
                        CAST(ISNULL([ATL], 0) AS DECIMAL(5, 2)) [ATL]
                 FROM
                 (
                     SELECT TL TLName,
                            RoleName,
                            Total
                     FROM #PACSubCnt
                     WHERE TL IS NOT NULL
                 ) s PIVOT(MAX(Total) FOR RoleName IN([TTR],
                                                      [JTR],
                                                      [TR],
                                                      [STR],
                                                      [ATL])) AS sq1
             ) PActualSubmission ON PActualSubmission.TLName = SubmissionGoal.TLName;
             DROP TABLE #ACSubCnt;
             DROP TABLE #SubGoal;
             DROP TABLE #AHDCnt;
             DROP TABLE #NewReqAssing;
             DROP TABLE #PACSubCnt;
             DROP TABLE #PNewReqAssing;


             --================================================
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


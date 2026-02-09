CREATE PROCEDURE [Beta_usp_Service_HiresVsHiresGoal_Trend_Chart_Url1_NewClient]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 29-SEPT-2023
-- Description	: graph url from email Daily Performance New Client Based Chart(Baseon Hired Date NOT Action Taken) CAB ID : 9893
--             Title/Target	Weeklyhires Role ID
--				  Trainee TR	0.25
--				  Jr. TR	    0.3			35
--				  TR			0.375		8
--                Sr. TR	    0.5			34	
--				  ATL	        0.5			13
--Parameters	: Exec [Beta_usp_Service_HiresVsHiresGoal_Trend_Chart_Url1_NewClient] '2017-04-01','2017-04-15',1,1 				   
-- Changed History
-- SrNo			Updated on			Updated By			Description
-- 1			11 APR 2024			Shailesh Desai		Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)				   
	
-- =============================================			
@StartDate  DATETIME = NULL	, ----'2019-04-01'
@EndDate    DATETIME = NULL	, ----'2019-04-15'
@Type       INT      = -1,
@LocationID INT      = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             
			  DECLARE @Legend varchar(max);
		DECLARE @ChartSeries varchar(max) = '';
		DECLARE @ChartColors varchar(max)= '';
		DECLARE @AxisLabels varchar(max)= '';
		DECLARE @ChartLegend varchar(max)= '';
		DECLARE @DataValueMarkers varchar(max)= '';
		DECLARE @Min int, @Max int;
		DECLARE @html varchar(max)='';
		DECLARE @Title varchar(max)= '';
		DECLARE @SubmissionGoalCount INT=0
		SET @Title = 'Start Goal Vs Start';

		 CREATE TABLE #TestTable
             (Axis               INT,
              Label              VARCHAR(50),
              HiresGoalCount     NUMERIC,
              HiresAchieveCount  NUMERIC,
              HiresonactuaCount  NUMERIC,
              SubmissionCount    NUMERIC,
              HiresBaselineCount NUMERIC
             );

			

--user goal 			
			DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)
			DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal decimal(9,2) ,HiresGoal decimal(9,2),InterviewGoal decimal(9,2),GPGoal decimal(9,2)
			,StartDate datetime
			,Enddate datetime
			)

			declare @DefaultGoal INT=1
			

			DECLARE @datediff INT=DATEDIFF(DAY,@startDate,@EndDate)
			--SELECT @StartDate = [dbo].[Udf_GetBusinessDaysBeforeFromDate](@Enddate,@datediff)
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
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal,startDate)
					SELECT up.UserID
					,TotalSubmissionGoals=sum(SubmissionGoal)
					,TotalInterviewGoals=sum(InterviewGoal)
					,TotalHiresGoals=sum(HiresGoal)
					,TotalGPGoal=sum(GPGoal)
					,Dates					 
					FROM @Weeks
					INNER JOIN Beta_vw_User_Goals up WITH(NOLOCK)				
						ON Dates between up.GoalStartDate AND up.GoalEndDate
					inner join usermaster um WITH(NOLOCK) on um.userID=up.userID
					where um.isactive=1					
					GROUP BY up.USERID	,Dates	
				END
			ELSE
				BEGIN
					INSERT INTO @DateWiseGoals(UserID,SubmissionGoal,InterviewGoal,HiresGoal,GPGoal,startDate)
					SELECT up.UserID
					,TotalSubmissionGoals=SUM(SubmissionGoal)
					,TotalInterviewGoals=SUM(InterviewGoal)
					,TotalHiresGoals=SUM(HiresGoal) 
					,TotalGPGoal=SUM(GPGoal)
					,Dates					
					 FROM @Weeks
					INNER JOIN Beta_vw_User_Goals up WITH(NOLOCK)				
						ON Dates between up.GoalStartDate AND up.GoalEndDate					
					inner join usermaster um WITH(NOLOCK) on um.userID=up.userID
					where um.isactive=1
					GROUP BY up.USERID	,Dates			
				END
			--end of goal
				
				

		select sum(submissiongoal) as submissiongoal
			,SUM(InterviewGoal) as InterviewGoal
			,SUM(HiresGoal) as HiresGoal
			,SUM(GPGoal)as GPGoal
			,CAST(dd.startdate AS DATE) as SDates
			,DATEPART(dw,CAST(dd.startdate AS DATE)) DayofWkNum	
		into #tmpGoal from @Weeks d
		left join @DateWiseGoals dd
			on CAST( dd.startdate AS DATE)=d.dates
		where dd.StartDate between @Startdate and @Enddate
		group by CAST(dd.startdate AS DATE) 
		
		--select * from #tmpGoal

		;WITH cteweekrange
                  AS (
                  SELECT DATEADD(wk, DATEDIFF(wk, 0, @StartDate), 0) AS startDate,
                         DATEADD(wk, DATEDIFF(wk, 0, @StartDate), 0) + 4 AS endDate
                  UNION ALL
                  SELECT DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 1, 0) AS startDate,
                         DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 1, 0) + 4 AS endDate
                  UNION ALL
                  SELECT DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 2, 0) AS startDate,
                         DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 2, 0) + 4 AS endDate
                  UNION ALL
                  SELECT DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 3, 0) AS startDate,
                         DATEADD(wk, DATEDIFF(wk, 0, @StartDate) - 3, 0) + 4 AS endDate)
                  SELECT startDate,
                         endDate,
                         ROW_NUMBER() OVER(ORDER BY startDate) SNO
                  INTO #weeks
                  FROM cteweekrange
                  ORDER BY startDate ASC
                  OPTION(MAXRECURSION 0);
				  
             WITH counts
                  AS (SELECT 0 AS HiresGoalCount,
                             COUNT(MSHired.MultipleSelectionID) AS HiresAchieveCount,
                             0 AS HiresonactuaCount,
                             COUNT(SM.SubmissionID) AS SubmissionCount,
                             0 AS HiresBaselineCount,
                             W.SNo
                      FROM MultipleSelection AS MS WITH (NOLOCK)
                           INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                           INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                           INNER JOIN dbo.Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID --hired Count
                           LEFT JOIN MultipleSelection MSHired WITH (NOLOCK) ON MSHired.ActionTaken = 7
                                                                                AND MSHired.SelectionID = Ms.SelectionID
                           LEFT JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MSHired.MultipleSelectionID
                           LEFT JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                                                           AND RM.ClientID <> 110
                                                                           AND OAM.HiringStatusID = 2
                           LEFT JOIN #weeks W ON CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(startDate AS DATE) AND CAST(endDate AS DATE)
						   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID
                      WHERE MS.ActionTaken = 3
                            AND SM.SubmissionStatus = 2
                            AND SS.ActionID >= 3
                            AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(W.startDate AS DATE) AND CAST(W.endDate AS DATE)
							AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
                      GROUP BY W.SNo)
					 
				, hiredCandiates
                  AS (SELECT MS.SelectionID,
                             CAST(E.EmploymentStartDate AS DATE) AS DT,
                             W.SNo
                      FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                           INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                           INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                           INNER JOIN CategoryMaster CatM WITH (NOLOCK) ON CatM.CategoryID = RM.CategoryID -- Added by Nehal for Export
                           INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           LEFT OUTER JOIN UserMaster RCName WITH (NOLOCK) ON RCName.UserID = RUT.ResourceCoordinator
                           LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
                           INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                           INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
                           LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                           LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
                           LEFT JOIN #weeks W ON CAST(E.EmploymentStartDate AS DATE) BETWEEN CAST(startDate AS DATE) AND CAST(endDate AS DATE)
                      WHERE OAM.HiringStatusID = 2
                            AND SS.ActionID = 7
                            AND Ms.ActionTaken = 7
                            AND CM.ClientID <> 110
                            AND CAST(E.EmploymentStartDate AS DATE) BETWEEN CAST(startDate AS DATE) AND CAST(endDate AS DATE)
							AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
                      GROUP BY MS.SelectionID,
                               CAST(E.EmploymentStartDate AS DATE),
                               W.SNo)


			
                  ----------------------Executing Main query---------------------------------
                  INSERT INTO #TestTable
                         SELECT w.SNo,
                                SUBSTRING(CONVERT(VARCHAR(11), w.startDate, 101), 1, 5),
                                HiresGoalCount =CAST(((5 * c.SubmissionCount) / 100) AS  VARCHAR),								                               
                                HiresAchieveCount=CASE  WHEN ( SELECT COUNT(1) FROM hiredCandiates
									WHERE DT BETWEEN CAST(W.startDate AS DATE) AND CAST(W.endDate AS DATE)) IS NULL
                                    THEN
										 0
                                    ELSE (SELECT COUNT(1) FROM hiredCandiates WHERE DT BETWEEN CAST(W.startDate AS DATE) AND CAST(W.endDate AS DATE)) END,
                                
                                HiresonactuaCount =
								
								 (SELECT SUM(HiresGoal) FROM #tmpGoal where DayofWkNum = W.SNo),
								c.SubmissionCount,
                                HiresBaselineCount =(SELECT((SUM(HiresGoal)*5)  / 5) * 0.85 FROM #tmpGoal where DayofWkNum = W.SNo)
								--(SELECT((SUM(totalCounts)*5)  / 5) * 0.85 FROM HiresBaselineCounts)
                         FROM #weeks w
                              LEFT JOIN counts c ON c.SNo = W.SNo
							 
			 -- Get distinct dats for the X axis
             SELECT @AxisLabels = @AxisLabels+Label+'|'
             FROM #TestTable
             GROUP BY Label
             ORDER BY Label ASC;
             SELECT @ChartLegend = @ChartLegend+Label+'|',
                    @ChartColors = @ChartColors+CONVERT(      VARCHAR(6), LEFT(NEWID(), 7))+',',
                    @DataValueMarkers = @DataValueMarkers+'N,000000,'+CAST(ROW_NUMBER() OVER(ORDER BY axis ASC) - 1 AS VARCHAR(10))+',-1,10|',
                    @ChartSeries =
             (
                 SELECT CAST(ISNULL(HiresGoalCount, 0) AS VARCHAR(50))+','
                 FROM #TestTable f4
                 FOR XML PATH('')
             )+'|',
                    @ChartSeries = @ChartSeries+
             (
                 SELECT CAST(ISNULL(HiresAchieveCount, 0) AS VARCHAR(100))+','
                 FROM #TestTable f4
                 FOR XML PATH('')
             )+'|',
                    @ChartSeries = @ChartSeries+
             (
                 SELECT CAST(ISNULL(HiresonactuaCount, 0) AS VARCHAR(100))+','
                 FROM #TestTable f4
                 FOR XML PATH('')
             )+'|',
                    @ChartSeries = @ChartSeries+
             (
                 SELECT CAST(ISNULL(HiresBaselineCount, 0) AS VARCHAR(100))+','
                 FROM #TestTable f4
                 FOR XML PATH('')
             )
             FROM #TestTable f1
             GROUP BY Label,
                      Axis
             ORDER BY Label;
             SET @ChartLegend = 'StartGoal (5% Of Total SubmissionGoal) | Start |Goal Based on actual (5% Of Actual Submission) | Baseline (85% of KPI))';
             SET @ChartSeries = SUBSTRING(@ChartSeries, 1, LEN(@ChartSeries)-1);
             SET @ChartSeries = REPLACE(@ChartSeries, ',|', '|');
             SET @ChartColors = '1b41b8,1bb843,96069B,ce1f1e';
             SET @AxisLabels = SUBSTRING(@AxisLabels, 1, LEN(@AxisLabels)-1);
             SET @ChartLegend = SUBSTRING(@ChartLegend, 1, LEN(@ChartLegend)-1);
             SET @DataValueMarkers = SUBSTRING(@DataValueMarkers, 1, LEN(@DataValueMarkers)-1);
 
             -- Prepare HTML
             --SELECT ChartUrl = 'http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';

			 SELECT ChartUrl = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';
             
			 DROP TABLE #weeks;
             DROP TABLE #TestTable;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO






CREATE PROCEDURE [Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1_NewClient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-SEPT-2023
	-- Description	: graph url from email Daily Performance New Client  Based Chart (Based on Interview date not action taken date) CAB ID : 9893

	--				  Title/Target	DailyInter  Role ID
	--				  Trainee TR	0.25
	--				  Jr. TR	    0.3			35
	--				  TR			0.35		8
	--                Sr. TR	    0.4			34	
	--				  ATL	        0.4			13

	--Parameters	: Exec [Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1_NewClient] '2017-04-01','2017-04-15',1,1 				   
	-- Changed History
	-- SrNo			Updated on			Updated By			Description
	-- 1			11 APR 2024			Shailesh Desai		Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)				   
	
	-- =============================================			
	@StartDate Datetime= NULL ----'2019-04-01'
	,@EndDate Datetime= NULL ----'2019-04-15'
	,@Type INT= -1
	,@LocationID int=0
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

		IF OBJECT_ID(N'tempdb..#TestTable') IS NOT NULL
			BEGIN
				DROP TABLE #TestTable
			END
		IF OBJECT_ID(N'tempdb..#tmpGoal') IS NOT NULL
			BEGIN
				DROP TABLE #tmpGoal
			END
		IF OBJECT_ID(N'tempdb..#weeks') IS NOT NULL
			BEGIN
				DROP TABLE #weeks
			END
	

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
		SET @Title='Interviews Goal Vs Interviews'

		CREATE TABLE #TestTable (
			 Axis INT
			,Label varchar(50)
			,InterviewGoalCount numeric
			,InterviewAchieveCount numeric
			,InterviewonActualCount numeric
			,SubmissionCount numeric
			,InterviewBaselineCount numeric);

--user goal 			
			DECLARE @Weeks table(Dates datetime,theDayName varchar(20),DayofWkNum int)
			DECLARE @DateWiseGoals TABLE(UserID INT,SubmissionGoal decimal(9,2) ,HiresGoal decimal(9,2),InterviewGoal decimal(9,2),GPGoal decimal(9,2)
			,StartDate datetime
			,Enddate datetime
			)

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
				
				--select * from @DateWiseGoals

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


		;WITH ctedaterange 
			AS (SELECT [Dates]=@StartDate ,DATENAME(dw,@StartDate) as theDayName
				,DATEpart(dw,CAST(@StartDate as  DATE)) as DayofWkNum
			UNION ALL
				SELECT [dates] + 1 ,DATENAME(dw,[dates] + 1) as theDayName 
				,DATEpart(dw,CAST([dates] + 1 as  DATE))as DayofWkNum
				FROM   ctedaterange 
				WHERE  [dates] + 1<= @EndDate) 

				SELECT [dates],theDayName,DayofWkNum
				into #weeks
				FROM   ctedaterange where DayofWkNum not in (1,7)
				OPTION (maxrecursion 0)



		;WITH counts as (
			SELECT
			CAST(MS.ActionTakenDate AS DATE) DT,
			DATEPART(dw,CAST(MS.ActionTakenDate AS DATE)) DayofWkNum,
			0 as InterviewGoalCount,
			COUNT(MSIN.SelectionID) As InterviewAchieveCount,
			0 as InterviewonActualCount,
			COUNT(SM.SubmissionID) As SubmissionCount,
			0 as InterviewBaselineCount
		FROM MultipleSelection AS MS WITH (NOLOCK)
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
			INNER JOIN dbo.Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			
			LEFT JOIN MultipleSelection MSIN WITH (NOLOCK) 
				ON MSIN.ActionTaken=5 and MSIN.SelectionID=Ms.SelectionID
			LEFT JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) 
				ON IT.MultipleSelectionID = MSIN.MultipleSelectionID
			--hired Count
			LEFT JOIN MultipleSelection MSHired WITH (NOLOCK) 
				ON MSHired.ActionTaken=7 AND MSHired.SelectionID=Ms.SelectionID
			LEFT JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) 
				ON OAT.MultipleSelectionID = MSHired.MultipleSelectionID
			LEFT  JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
			LEFT JOIN RequirementMaster RM WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
				AND RM.ClientID<>110 AND OAM.HiringStatusID=2
			INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID = RM.ClientID	
		WHERE MS.ActionTaken = 3
			AND SM.SubmissionStatus = 2
			AND SS.ActionID >= 3	
			AND CAST(MS.ActionTakenDate AS DATE) 
			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
			AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
			GROUP BY CAST(MS.ActionTakenDate AS DATE)	
		)
	
	,interviewachieved as 
	(
		SELECT MS.SelectionID ,CAST( ID.InterviewDateTime AS DATE) DT
		FROM InterviewMaster IM WITH (NOLOCK)
			INNER JOIN InterviewDetail ID WITH (NOLOCK) ON ID.InterviewID = IM.InterviewID 
			INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
			INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
			LEFT OUTER JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID = ID.InterviewResultID
			LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RM.RequirementID = RUT.RequirementID
			LEFT OUTER JOIN UserMaster ACuser WITH (NOLOCK) ON ACuser.UserID = RUT.AccountManager
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID
			LEFT OUTER JOIN ClientMaster CltM WITH (NOLOCK) ON RM.ClientID = CltM.ClientID
			LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID

		  WHERE  SS.ActionID >=  5 AND MS.ActionTaken = 5
							AND SS.ActionID NOT IN (8,9,10)
				and CAST( ID.InterviewDateTime AS DATE) IN (SELECT CAST(w.dates as date) FROM #weeks w)
				AND CAST(CltM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
		GROUP BY MS.SelectionID,CAST( ID.InterviewDateTime AS DATE)

	)
	
----------------------Executing Main query---------------------------------
		INSERT INTO #TestTable
			
		SELECT 
			w.DayofWkNum
			,SUBSTRING(CONVERT(VARCHAR(11),w.Dates,101),1,5)
			,InterviewGoalCount =((submissiongoal*20)/100 )
			,CASE WHEN (SELECT COUNT(1) FROM interviewachieved where DT = CAST(W.Dates as date)) IS NULL THEN 0 ELSE (SELECT COUNT(1) FROM interviewachieved where DT = CAST(W.Dates as date)) END
			,InterviewonActualCount= CAST(((20*c.SubmissionCount)/100)As Varchar)
			,c.SubmissionCount
			,InterviewBaselineCount=tg.InterviewGoal
			 FROM #weeks w
		LEFT JOIN counts c on c.DayofWkNum=w.DayofWkNum and w.Dates = c.DT
		LEFT JOIN #tmpGoal tg on tg.DayofWkNum=w.DayofWkNum and tg.sDates = c.DT
		-- Get distinct dats for the X axis
		SELECT @AxisLabels = @AxisLabels + Label + '|'
		FROM #TestTable
		GROUP BY Label
		ORDER BY Label ASC;

		
		
		SELECT
			@ChartLegend = @ChartLegend + Label + '|',
			@ChartColors = @ChartColors + CONVERT(varchar(6),LEFT(newid(),7)) + ',',
			@DataValueMarkers = @DataValueMarkers +'N,000000,'+CAST(ROW_NUMBER() OVER ( ORDER BY axis asc ) -1 AS VARCHAR(10)) +',-1,10|',
			@ChartSeries =  ( SELECT CAST(ISNULL(InterviewGoalCount,0) AS varchar(50)) +','
                                           FROM #TestTable f4                                          
                                           FOR XML PATH ('')
                                   ) + '|',
			@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(InterviewAchieveCount,0) AS varchar(100)) +','
                                           FROM #TestTable f4                                           
                                          FOR XML PATH ('')
                                   ) 
			+ '|',
			@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(InterviewonActualCount,0) AS varchar(100)) +','
                                           FROM #TestTable f4                                           
                                          FOR XML PATH ('')
                                   ) 
								   + '|',
			@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(InterviewBaselineCount,0) AS varchar(100)) +','
                                           FROM #TestTable f4                                           
                                          FOR XML PATH ('')
                                   ) 
			FROM #TestTable f1
			GROUP BY Label,Axis
			ORDER BY Label;

			
			set @ChartLegend='InterviewsGoal (20% of Total SubmissionGoal) | Completed  Interviews | Goal Based on actual (20% of Actual Submission) | Base line (85% of KPI))'
			set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);
			set @ChartSeries = REPLACE(@ChartSeries,',|','|');
			set @ChartColors='1b41b8,1bb843,96069B,ce1f1e'
			set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
			set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
			set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);
			
		-- Prepare HTML
			--select ChartUrl='http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&' 

			SELECT ChartUrl = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';


			drop table #weeks
			drop table #TestTable
			DROP TABLE #tmpGoal

	   END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


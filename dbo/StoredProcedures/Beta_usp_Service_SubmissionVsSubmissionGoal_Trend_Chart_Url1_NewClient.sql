CREATE PROCEDURE [Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1_NewClient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-SEPT-2023
	-- Description	: graph url from email Daily Performance New Client Based Chart CAB ID : 9893
			  
	--				Title/Target	Daily Subs  Role ID
	--				  Trainee TR	1
	--				  Jr. TR	   1.2			35
	--				  TR	       1.6			8
	--                Sr. TR	    2			34	
	--				  ATL	        2			13

	--Parameters	: Exec [Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1_NewClient] '2017-04-01','2017-04-15',1,1 					   
	-- Changed History
	-- SrNo			Updated on			Updated By			Description
	-- 1			11 APR 2024			Shailesh Desai		Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)		   
	
	-- =============================================			
 	@StartDate Datetime= NULL ----'2017-04-01'
	,@EndDate Datetime= NULL ----'201704-15'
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
		SET @Title='Submission Goal Vs Submission'

		CREATE TABLE #TestTable (
			 Axis INT
			,Label varchar(50)
			,SubmissionGoalCount numeric
			,SubmissionAchieveCount numeric
			,SubmissionBaselineCount numeric)
			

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
			DATEPART(dw,CAST(MS.ActionTakenDate AS DATE)) DayofWkNum,
			0 as SubmissionGoalCount,
			COUNT(SM.SubmissionID) As SubmissionAchieveCount,
			0 as SubmissionBaselineCount,
			CAST(MS.ActionTakenDate AS DATE) DT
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
			--AND SS.ActionID Not IN (8,9,10)
			AND CAST(MS.ActionTakenDate AS DATE) 
			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
			AND CAST(CM.CreatedDate AS DATE) >= CAST(DATEADD(YEAR, -1, GETDATE()) AS DATE)
				GROUP BY CAST(MS.ActionTakenDate AS DATE)
		--GROUP BY CAST(MS.ActionTakenDate AS DATE) ,  DATEPART(dw, CAST(MS.ActionTakenDate AS DATE))
)

--, goalcounts as (
--		 		SELECT UM.userID,sum(UserGoal.TotalSubmissionGoals) as totalCounts
--				,DATEPART(dw,CAST(GoalstartDate AS DATE)) DayofWkNum
--				,CAST(GoalstartDate AS DATE) DT

--				--(CASE WHEN UM.RoleID=35 THEN  Count(1) *1.2
--				--	WHEN UM.RoleID=34 THEN  Count(1) *2
--				--	WHEN UM.RoleID=8 THEN  Count(1) *1.6
--				--	WHEN UM.RoleID=13 THEN  Count(1) *2
--				--	ELSE  Count(1) * 0
--				--	END) as totalCounts
--				FROM UserMaster AS UM WITH (NOLOCK) 
--					LEFT JOIN(
--					Select UserID
--						,TotalSubmissionGoals=SubmissionGoal
--						,TotalInterviewGoals=InterviewGoal
--						,TotalHiresGoals=HiresGoal  
--						,TotalGPGoal=GPGoal
--						,dates
						
--					FROM #tmpGoal 	
--						)UserGoal On UserGoal.UserID=um.UserID
--				JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
--				WHERE UM.IsActive=1
--				GROUP BY UM.UserID,CAST(GoalstartDate AS DATE)


--				) 
----------------------Executing Main query---------------------------------
		
		--select * from #tmpGoal

		INSERT INTO #TestTable		
		SELECT 
			w.DayofWkNum
			,SUBSTRING(CONVERT(VARCHAR(11),w.Dates,101),1,5)
			, SubmissionGoalCount = SubmissionAchieveCount
			,CASE WHEN c.SubmissionAchieveCount IS NULL THEN 0 ELSE c.SubmissionAchieveCount END
			,SubmissionBaselineCount=tg.submissionGoal
				--(SELECT submissiongoal  FROM #tmpGoal where SDates = CAST(W.Dates as date))
				--CASE WHEN gc.totalCounts IS NULL THEN 0 ELSE gc.totalCounts END
			 from #weeks w
		LEFT JOIN counts c on c.DayofWkNum=w.DayofWkNum and w.Dates = c.DT
		LEFT JOIN #tmpGoal tg on tg.DayofWkNum=w.DayofWkNum and tg.sDates = c.DT
		
		 
	
	   	-- Get distinct dats for the X axis
	   	SELECT @AxisLabels = @AxisLabels + Label + '|'
	   	FROM #TestTable
	   	GROUP BY Label
	   	ORDER BY Label ASC;

	   	SELECT        @Min = MIN(SubmissionAchieveCount) -1,
	   				  @Max = min(SubmissionGoalCount) +1
	   	FROM #TestTable;

	   	SELECT
	   		@ChartLegend = @ChartLegend + Label + '|',
	   		@ChartColors = @ChartColors + CONVERT(varchar(6),LEFT(newid(),7)) + ',',
	   		@DataValueMarkers = @DataValueMarkers +'N,000000,'+CAST(ROW_NUMBER() OVER ( ORDER BY axis asc ) -1 AS VARCHAR(10)) +',-1,10|',
	   		@ChartSeries =  ( SELECT CAST(ISNULL(SubmissionGoalCount,0) AS varchar(50)) +','
                                              FROM #TestTable f4                                          
                                              FOR XML PATH ('')
                                      ) + '|',
	   		@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(SubmissionAchieveCount,0) AS varchar(50)) +','
                                              FROM #TestTable f4                                           
                                              FOR XML PATH ('')
                                      ) + '|',
	   					@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(SubmissionBaselineCount,0) AS varchar(50)) +','
                                              FROM #TestTable f4                                           
                                              FOR XML PATH ('')
                                      ) 

	   		FROM #TestTable f1
	   		GROUP BY Label,Axis
	   		ORDER BY Label;
			 
        
	   		--set @ChartLegend='SubmissionGoal | Submission | Submission Baseline.'
	   		set @ChartLegend='SubmissionGoal | Submission | Baseline (85% of SubmissionGoal)) '
	   		set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);
	   		set @ChartSeries = REPLACE(@ChartSeries,',|','|');
	   		set @ChartColors = SUBSTRING(@ChartColors,1,LEN(@ChartColors)-1);
	   		set @ChartColors='1b41b8,1bb843,ce1f1e'
	   		set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
	   		set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
	   		set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);

	   		--SELECT  @ChartSeries
	   -- Prepare HTML
	   	--select ChartUrl='http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&' 

		SELECT ChartUrl = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';


			drop table #weeks
			drop table #TestTable


	   END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


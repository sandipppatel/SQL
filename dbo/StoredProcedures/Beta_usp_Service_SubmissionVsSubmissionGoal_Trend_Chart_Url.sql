CREATE PROCEDURE [Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 17/04/2019
	-- Description	: graph url from email Performance Based Chart 
	--Parameters	: Exec [Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url] '2017-01-01','2017-01-10',1,1 		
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
			,SubmissionGoalCount int
			,SubmissionAchieveCount int);


	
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
			 CAST(MS.ActionTakenDate AS DATE) ActionTakenDate ,		
			0 as SubmissionGoalCount,
			COUNT(SM.SubmissionID) As SubmissionAchieveCount
		FROM MultipleSelection AS MS WITH (NOLOCK)
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
			INNER JOIN dbo.Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			LEFT JOIN UserMaster UM WITH (NOLOCK)on MS.UserID=UM.UserID
		WHERE MS.ActionTaken = 3
			AND SM.SubmissionStatus = 2
			AND SS.ActionID >= 3
			AND UM.RoleID=8
			AND CAST(MS.ActionTakenDate AS DATE) 
			BETWEEN  CAST(@StartDate AS DATE)
			AND CAST(@EndDate AS DATE)
		GROUP BY  CAST(MS.ActionTakenDate AS DATE) 

		


)

----------------------Executing Main query---------------------------------
		INSERT INTO #TestTable		
		SELECT 
			w.DayofWkNum
			,CONVERT(VARCHAR(11),w.Dates,101)
			,SubmissionGoalCount =(SELECT sum(UserGoal.TotalSubmissionGoals) from UserAttendance AS UA WITH (NOLOCK)
				JOIN UserMaster AS UM WITH (NOLOCK) ON UA.UserID=UM.UserID
				LEFT JOIN(
												Select UserID
						,TotalSubmissionGoals=SubmissionGoal
						,TotalInterviewGoals=InterviewGoal
						,TotalHiresGoals=HiresGoal  
						,TotalGPGoal=GPGoal  
					FROM @DateWiseGoals	
												 )UserGoal On UserGoal.UserID=um.UserID
				JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
				WHERE UM.RoleID=8
				AND CAST(UA.InTime AS DATE) = CAST(w.Dates AS DATE)
				)
			,CASE WHEN c.SubmissionAchieveCount IS NULL THEN 0 ELSE c.SubmissionAchieveCount END
			 from #weeks w
		LEFT JOIN counts c on c.ActionTakenDate=w.Dates
	



		-- Get distinct dats for the X axis
		SELECT @AxisLabels = @AxisLabels + Label + '|'
		FROM #TestTable
		GROUP BY Label
		ORDER BY Label ASC;


		

		SELECT        @Min = MIN(SubmissionAchieveCount) -1,
					  @Max = MAX(SubmissionGoalCount) +1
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
                                   ) 
			FROM #TestTable f1
			GROUP BY Label,Axis
			ORDER BY Label;
			 
			
			set @ChartLegend='SubmissionGoal | Submission'
			set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);
			set @ChartSeries = REPLACE(@ChartSeries,',|','|');
			set @ChartColors = SUBSTRING(@ChartColors,1,LEN(@ChartColors)-1);
			set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
			set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
			set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);
 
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






CREATE PROCEDURE [dbo].[usp_SA_Service_InterviewVsInterviewGoal_Trend_Chart_Url1]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 18/04/2019
	-- Description	: graph url from email Performance Based Chart (Based on Interview date not action taken date)

	--				  Title/Target	DailyInter  Role ID
	--				  Trainee TR	0.25
	--				  Jr. TR	    0.3			35
	--				  TR			0.35		8
	--                Sr. TR	    0.4			34	
	--				  ATL	        0.4			13

	--Parameters	: Exec [usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1] '2017-04-01','2017-04-15',1,1 	
	--Sno.					 Updated On			Updated By				Comments
	--1					    23-04-2024        Brajesh			Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)  
	-- =============================================			
	@StartDate Datetime= NULL ----'2019-04-01'
	,@EndDate Datetime= NULL ----'2019-04-15'
	,@Type INT= -1
	,@LocationID int=0
	,@CompanyID int = 14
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
		SET @Title='Interviews Goal Vs Interviews'

		CREATE TABLE #TestTable (
			 Axis INT
			,Label varchar(50)
			,InterviewGoalCount numeric
			,InterviewAchieveCount numeric
			,InterviewonActualCount numeric
			,SubmissionCount numeric
			,InterviewBaselineCount numeric);

	
	IF(DATEDIFF(dd,@StartDate,@EndDate) = 0)
		BEGIN
			SET @StartDate = DATEADD(day,-1,@StartDate)
		END
	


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
			
		WHERE MS.ActionTaken = 3
			AND SM.SubmissionStatus = 2
			AND SS.ActionID >= 3
			and ss.CompanyID = @CompanyID
			--AND SS.ActionID Not IN (8,9,10)
			AND CAST(MS.ActionTakenDate AS DATE) 
			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
			GROUP BY CAST(MS.ActionTakenDate AS DATE)
		--GROUP BY CAST(MS.ActionTakenDate AS DATE) , DATEPART(dw, CAST(MS.ActionTakenDate AS DATE))
		),
	submissiongoalcounts as (
				SELECT UM.RoleID,
				(CASE WHEN UM.RoleID=8 THEN  Count(1) *1.6
					WHEN UM.RoleID=54 THEN  Count(1) *2
					ELSE  Count(1) * 0
					END) as totalCounts
				FROM UserMaster AS UM WITH (NOLOCK) 
				INNER JOIN (  
          SELECT   userid, uct.companyid  
          FROM     usercompanytxn uct WITH (nolock)  
          WHERE    companyid = @CompanyID  
          GROUP BY userid, companyid ) uct  ON uct.userid = um.userid
				inner JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
				WHERE UM.IsActive=1
				GROUP BY UM.RoleID

				),
	interviewachieved as 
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
		  and ss.CompanyID = @CompanyID
							AND SS.ActionID NOT IN (8,9,10)
				and CAST( ID.InterviewDateTime AS DATE) IN (SELECT CAST(w.dates as date) FROM #weeks w)
		GROUP BY MS.SelectionID,CAST( ID.InterviewDateTime AS DATE)

	),
	interviewBaselinecounts AS(
		SELECT UM.RoleID,
				(CASE WHEN UM.RoleID=8 THEN  Count(1) *0.35
					WHEN UM.RoleID=54 THEN  Count(1) *0.4
					ELSE  Count(1) * 0
					END) as totalCounts
				FROM UserMaster AS UM WITH (NOLOCK) 
				INNER JOIN (  
          SELECT   userid, uct.companyid  
          FROM     usercompanytxn uct WITH (nolock)  
          WHERE    companyid = @CompanyID  
          GROUP BY userid, companyid ) uct  ON uct.userid = um.userid
				inner JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
				WHERE UM.IsActive=1
				GROUP BY UM.RoleID
	)


	
	

----------------------Executing Main query---------------------------------
		INSERT INTO #TestTable		
		SELECT 
			w.DayofWkNum
			,SUBSTRING(CONVERT(VARCHAR(11),w.Dates,101),1,5)
			,InterviewGoalCount =(SELECT (SUM(totalCounts)*20)/100 FROM submissiongoalcounts where DT = CAST(W.Dates as date))

			,CASE WHEN (SELECT COUNT(1) FROM interviewachieved where DT = CAST(W.Dates as date)) IS NULL THEN 0 ELSE (SELECT COUNT(1) FROM interviewachieved where DT = CAST(W.Dates as date)) END
			,InterviewonActualCount= CAST(((20*c.SubmissionCount)/100)As Varchar)
			,c.SubmissionCount
			,InterviewBaselineCount=(SELECT SUM(totalCounts) FROM interviewBaselinecounts where DT = CAST(W.Dates as date))

			 FROM #weeks w
		LEFT JOIN counts c on c.DayofWkNum=w.DayofWkNum and w.Dates = c.DT
	
		-- Get distinct dats for the X axis
		SELECT @AxisLabels = @AxisLabels + Label + '|'
		FROM #TestTable
		GROUP BY Label
		ORDER BY Label ASC;

		--Select  @AxisLabels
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

			--SELECT @DataValueMarkers

			--set @ChartLegend='InterviewsGoal | Interviews | Goal Based on actual|Base line.'
			set @ChartLegend='InterviewsGoal (20% of Total SubmissionGoal) | Completed  Interviews | Goal Based on actual (20% of Actual Submission) | Base line (85% of KPI))'
			set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);
			set @ChartSeries = REPLACE(@ChartSeries,',|','|');
			--set @ChartColors = SUBSTRING(@ChartColors,1,LEN(@ChartColors)-1);
			set @ChartColors='1b41b8,1bb843,96069B,ce1f1e'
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


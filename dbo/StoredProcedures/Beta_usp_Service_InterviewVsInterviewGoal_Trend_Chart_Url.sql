CREATE PROCEDURE [Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 18/04/2019
	-- Description	: graph url from email Performance Based Chart 
	--Parameters	: Exec [Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url] '2014-12-02','2014-12-02',1,1 				   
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
		SET @Title='Interviews Goal Vs Interviews'

		CREATE TABLE #TestTable (
			 Axis INT
			,Label varchar(50)
			,InterviewGoalCount int
			,InterviewAchieveCount int);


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
			 CAST(MS.ActionTakenDate AS DATE) ActionTakenDate ,			
				0 as InterviewGoalCount,
				COUNT(1) As InterviewAchieveCount
		FROM MultipleSelection AS MS WITH (NOLOCK)
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
			INNER JOIN dbo.InterviewTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.InterviewMaster AS SM WITH (NOLOCK) ON SM.InterviewID = ST.InterviewID
			INNER JOIN dbo.Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
			LEFT JOIN UserMaster UM WITH (NOLOCK)on MS.UserID=UM.UserID
		WHERE MS.ActionTaken =5 
			AND SS.ActionID >= 5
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
			,InterviewGoalCount =(((SELECT COUNT(UM.UserID) * 3 from UserAttendance AS UA WITH (NOLOCK)
				JOIN UserMaster AS UM WITH (NOLOCK) ON UA.UserID=UM.UserID
				JOIN RoleMaster AS RM WITH (NOLOCK) ON UM.RoleID=RM.RoleID
				WHERE UM.RoleID=8
				AND CAST(UA.InTime AS DATE) = CAST(w.Dates AS DATE)
				)*20)/100)

			,CASE WHEN c.InterviewAchieveCount IS NULL THEN 0 ELSE c.InterviewAchieveCount END
			 FROM #weeks w
		LEFT JOIN counts c on c.ActionTakenDate=w.Dates
	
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
			FROM #TestTable f1
			GROUP BY Label,Axis
			ORDER BY Label;
			

			set @ChartLegend='InterviewsGoal | Interviews.'
			set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);
			set @ChartSeries = REPLACE(@ChartSeries,',|','|');
			set @ChartColors = SUBSTRING(@ChartColors,1,LEN(@ChartColors)-1);
			set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
			set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
			set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);
 
	-- Prepare HTML
		select ChartUrl='http://chart.apis.google.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&' 


			drop table #weeks
			drop table #TestTable

	   END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


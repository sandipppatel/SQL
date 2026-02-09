

CREATE PROCEDURE [Beta_usp_Service_AdminHeader_DailyTrendChart_Url]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 02/04/2020
	-- Description	: graph url from email 
	--Parameters	: Exec [usp_Service_AdminHeader_Trend_Chart_Url] '2019/09/05','2019/09/05',1,1 	
	-- =============================================			
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

		--DECLARE @Legend varchar(max);
		--DECLARE @ChartSeries varchar(max) = '';
		--DECLARE @ChartColors varchar(max)= '';
		--DECLARE @AxisLabels varchar(max)= '';
		--DECLARE @ChartLegend varchar(max)= '';
		--DECLARE @DataValueMarkers varchar(max)= '';
		--DECLARE @Min int, @Max int;
		--DECLARE @html varchar(max)='';
		--DECLARE @Title varchar(max)= '';

		DECLARE @Datebefore varchar(100)='';
		DECLARE @EndDateBeforeaDay Datetime=NULL,
			 @StartDate Datetime=NULL
			 ,@EndDate Datetime=NULL
			 ,@Type INT= -1
			 ,@LocationID int=0

		--set @Title='Requrement Vs Submission Trend'
		--CREATE TABLE #TestTable (Axis int
		--					,Months int
		--					,Years int
		--					,Label varchar(500)
		--					,ReqCount int
		--					,SubmissionCount int
		--					,InterviewCount int
		--					,HiredCount int);
		--insert INTO #TestTable
		--exec usp_AdminHeader_Trend_Chart @StartDate,@EndDate,@Type,@LocationID

		---- Prepare the data for the chart
		--SELECT  ChangeDate   = Label,
		--		  Change =Label ,
		--		  ReqCount = ReqCount,
		--		  SubmissionCount = SubmissionCount,
		--		  day1 = CAST(Label as datetime)
		--INTO #FinalData
		--FROM #TestTable where Years=YEAR(@StartDate) or Years=year(@EndDate)
		----GROUP BY Label;
 
		---- Get distinct dats for the X axis
		--SELECT @AxisLabels = @AxisLabels + ChangeDate + '|'-- LEFT(DATENAME(m,ChangeDate),3) +' '+ CONVERT(varchar(5),DAY(ChangeDate)) + '|'
		--FROM #FinalData
		--GROUP BY ChangeDate,day1
		--ORDER BY day1 ASC;

		---- Get MIN and MAX values to scale the chart correctly
		--SELECT        @Min = MIN(ReqCount) -1,
		--			  @Max = MAX(SubmissionCount) +1
		--FROM #FinalData;
 
		---- Prepare Chart legend, dynamically generate colors, define data value markers and chart series
		---- Chart series must be in the following format |series1_val1,series1_val2,series1_val3|series2_val1,series2_val2,series2_val3| … where each part between | | belongs to separate value on X axis
		--SELECT  @ChartLegend = @ChartLegend + Change + '|',
		--	   @ChartColors = @ChartColors + CONVERT(varchar(6),LEFT(newid(),6)) + ',',
		--	   @DataValueMarkers = @DataValueMarkers +'N,000000,'+CAST(ROW_NUMBER() OVER ( ORDER BY Change asc ) -1 AS VARCHAR(10)) +',-1,10|',
		--	   @ChartSeries =  ( SELECT CAST(ISNULL(SubmissionCount,0) AS varchar(50)) +','
  --                                         FROM #FinalData f4
  --                                         --RIGHT JOIN (SELECT DISTINCT ChangeDate,f2.Change
  --                                         --            FROM #FinalData
  --                                         --            OUTER APPLY (SELECT DISTINCT Change FROM #FinalData ) f2
  --                                         --            ) f3
  --                                         --     ON f3.ChangeDate = f4.ChangeDate --and f3.Change = f4.Change
  --                                         --WHERE f3.Change = f1.Change
  --                                         --ORDER BY f3.ChangeDate
  --                                         FOR XML PATH ('')
  --                                 ) + '|',
		--	@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(ReqCount,0) AS varchar(50)) +','
  --                                         FROM #FinalData f4
  --                                         --RIGHT JOIN (SELECT DISTINCT ChangeDate,f2.Change
  --                                         --            FROM #FinalData
  --                                         --            OUTER APPLY (SELECT DISTINCT Change FROM #FinalData ) f2
  --                                         --            ) f3
  --                                         --     ON f3.ChangeDate = f4.ChangeDate --and f3.Change = f4.Change
  --                                         --WHERE f3.Change = f1.Change
  --                                         --ORDER BY f3.ChangeDate
  --                                         FOR XML PATH ('')
  --                                 ) + '|'
		--	FROM #FinalData f1
		--	GROUP BY Change
		--	ORDER BY Change;
			 
		--	 --Set @DataValueMarkers='0:|10|20|30|40|50|60|70|80|90|100|'
		--	-- Remove last character “|” or “,” from dynamically created strings
		--	set @ChartLegend='Submission Count|Req Count |'
		--	set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-2);
		--	set @ChartSeries = REPLACE(@ChartSeries,',|','|');
		--	set @ChartColors = SUBSTRING(@ChartColors,1,LEN(@ChartColors)-1);
		--	set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
		--	set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
		--	set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);
 
	-- Prepare HTML
		CREATE TABLE #FinalUrl (ChartUrl VARCHAR(4000));
		--Insert into #FinalUrl
		--select 'http://chart.apis.google.com/chart?cht=lc&chs=660x250&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,ff0000,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&' 


		--SET @StartDate = CAST(@StartDate AS DATE)
		--SET @EndDate = CAST(@EndDate AS DATE)
		SET @EndDate = GETDATE()  
		If DATENAME(dw,GETDATE()) = 'Monday'
		BEGIN
			 SET @StartDate = DATEADD(day, -2 , GETDATE())  
		END
		ELSE
		BEGIN
			 SET @StartDate = DATEADD(MINUTE, -1439, GETDATE())  
		 END

		--IF(DATEDIFF(dd,@StartDate,@EndDate) = 0)
		--BEGIN
		--	SET @StartDate = DATEADD(day,-1,@StartDate)
		--END

		--insert INTO #FinalUrl
		--EXEC usp_Service_Submission_Trend_Chart_Url @StartDate,@EndDate,@Type,@LocationID

		
		----Change For Adding 3 Charts (30-4-2019)(Sweta Rana)
	
		SET @EndDateBeforeaDay=DATEADD(day,-1,@EndDate)
		SELECT @Datebefore = [dbo].[Udf_GetBusinessDaysBeforeFromDate](@EndDateBeforeaDay,15)

		--SET @Datebefore=(SELECT DATEADD(DD,1,@Datebefore))

		----SubmissionVsSubmissionGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1 @Datebefore ,@EndDate,@Type,@LocationID

		----InterviewsVsInterviewsGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID

		----HiresVsHiresGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_HiresVsHiresGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID


		SELECT * FROM #FinalUrl
 
		--DROP TABLE #TestTable
		--DROP TABLE #FinalData
		DROP TABLE #FinalUrl
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


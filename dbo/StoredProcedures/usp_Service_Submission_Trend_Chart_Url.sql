
CREATE PROCEDURE [usp_Service_Submission_Trend_Chart_Url]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 08/04/2019
	-- Description	: graph url from email Submission Based Chart with Interview and Hired
	--Parameters	: Exec [usp_Service_Submission_Trend_Chart_Url] '2017-01-04','2017-01-04',2,1 				   
	-- Changed History
	-- SrNo			Updated on			Updated By			Description
	-- 1			11 APR 2024			Shailesh Desai		Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)		   
	
	-- =============================================			
	@StartDate Datetime=NULL
	,@EndDate Datetime=NULL
	,@Type INT= -1
	,@LocationID int=0
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

--declare @CurrentDate datetime= dateadd(day,-50, GETDATE())

--DECLARE @StartDate DATETIME
--DECLARE @EndDate DATETIME

--SET @StartDate =DATEADD(dd,  0, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, @CurrentDate)) - 1, 0))
--SET @EndDate =DATEADD(dd,  6, DATEADD(ww, DATEDIFF(ww, 0, DATEADD(dd, -1, @CurrentDate)) - 1, 0))

DECLARE @Legend varchar(max);
		DECLARE @ChartSeries varchar(max) = '';
		DECLARE @ChartColors varchar(max)= '';
		DECLARE @AxisLabels varchar(max)= '';
		DECLARE @ChartLegend varchar(max)= '';
		DECLARE @DataValueMarkers varchar(max)= '';
		DECLARE @Min int, @Max int;
		DECLARE @html varchar(max)='';
		DECLARE @Title varchar(max)= '';

		SET @Title='Submission Vs Interview Vs Hired Trend'
		CREATE TABLE #TestTable (
			 Axis INT
			,Label varchar(50)
			,SubmissionCount int
			,InterviewCount int
			,HiredCount int);
	
	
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
			COUNT(SM.SubmissionID) As SubmissionCount,
			COUNT(MSIN.SelectionID) As InterviewCount,
			COUNT(MSHired.MultipleSelectionID) As HiredCount
			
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
			--AND SS.ActionID Not IN (8,9,10)
			AND CAST(MS.ActionTakenDate AS DATE) 
			BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
			AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
		GROUP BY DATEPART(dw, CAST(MS.ActionTakenDate AS DATE))

		


)
----------------------Executing Main query---------------------------------
		INSERT INTO #TestTable		
		SELECT 
			w.DayofWkNum
			,CONVERT(VARCHAR(11),w.Dates,101)
			,c.SubmissionCount
			,c.InterviewCount
			,c.HiredCount from #weeks w
		LEFT JOIN counts c on c.DayofWkNum=w.DayofWkNum
	
		

		-- Get distinct dats for the X axis
		SELECT @AxisLabels = @AxisLabels + Label + '|'
		FROM #TestTable
		GROUP BY Label
		ORDER BY Label ASC;

		SELECT        @Min = MIN(InterviewCount) -1,
					  @Max = MAX(SubmissionCount) +1
		FROM #TestTable;
 	
		SELECT
			@ChartLegend = @ChartLegend + Label + '|',
			@ChartColors = @ChartColors + CONVERT(varchar(6),LEFT(newid(),6)) + ',',
			@DataValueMarkers = @DataValueMarkers +'N,000000,'+CAST(ROW_NUMBER() OVER ( ORDER BY axis asc ) -1 AS VARCHAR(10)) +',-1,10|',
			@ChartSeries =  ( SELECT CAST(ISNULL(SubmissionCount,0) AS varchar(50)) +','
                                           FROM #TestTable f4                                          
                                           FOR XML PATH ('')
                                   ) + '|',
			@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(InterviewCount,0) AS varchar(50)) +','
                                           FROM #TestTable f4                                           
                                           FOR XML PATH ('')
                                   ) + '|',
			@ChartSeries =@ChartSeries+  ( SELECT CAST(ISNULL(HiredCount,0) AS varchar(50)) +','
                                           FROM #TestTable f4                                           
                                           FOR XML PATH ('')
                                   ) + '|'
			FROM #TestTable f1
			GROUP BY Label,Axis
			ORDER BY Label;
			 
			 --Set @DataValueMarkers='0:|10|20|30|40|50|60|70|80|90|100|'
			-- Remove last character “|” or “,” from dynamically created strings
			set @ChartLegend='Submission | Interview | Hired '
			set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-2);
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


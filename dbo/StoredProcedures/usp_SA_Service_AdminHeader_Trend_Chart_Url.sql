

CREATE PROCEDURE [dbo].[usp_SA_Service_AdminHeader_Trend_Chart_Url]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 01/12/2017
	-- Description	: graph url from email 
	--Parameters	: Exec [usp_Service_AdminHeader_Trend_Chart_Url] '2019/09/05','2019/09/05',1,1 	
	
	--Modified Date : 11-9-2019
	--Changes the number of days before to change the start date and show data for only 15 days in charts			   
	-- =============================================			
	@StartDate Datetime=NULL
	,@EndDate Datetime=NULL
	,@Type INT= -1
	,@LocationID int=0
	,@CompanyID int = 14
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;
		DECLARE @Datebefore varchar(100)='';
		DECLARE @EndDateBeforeaDay Datetime=NULL

	-- Prepare HTML
		CREATE TABLE #FinalUrl (ChartUrl VARCHAR(4000));
		--Insert into #FinalUrl
		--select 'http://chart.apis.google.com/chart?cht=lc&chs=660x250&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxt=x&chxs=0,ff0000,12,0,lt&chxt=x,y&chxl=0:|10|20|30|40|50|60|70|80|90|100|0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&' 


		SET @StartDate = CAST(@StartDate AS DATE)
		SET @EndDate = CAST(@EndDate AS DATE)

		IF(DATEDIFF(dd,@StartDate,@EndDate) = 0)
		BEGIN
			SET @StartDate = DATEADD(day,-1,@StartDate)
		END

		SET @EndDateBeforeaDay=DATEADD(day,-1,@EndDate)
		SELECT @Datebefore = [dbo].[Udf_GetBusinessDaysBeforeFromDate](@EndDateBeforeaDay,15)

		----SubmissionVsSubmissionGoal
		insert INTO #FinalUrl
		EXEC usp_SA_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1 @Datebefore ,@EndDate,@Type,@LocationID,@CompanyID

		----InterviewsVsInterviewsGoal
		insert INTO #FinalUrl
		EXEC usp_SA_Service_InterviewVsInterviewGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID,@CompanyID

		----HiresVsHiresGoal
		insert INTO #FinalUrl
		EXEC usp_SA_Service_HiresVsHiresGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID,@CompanyID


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


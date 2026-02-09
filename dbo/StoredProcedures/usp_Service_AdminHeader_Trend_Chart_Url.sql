
CREATE PROCEDURE [usp_Service_AdminHeader_Trend_Chart_Url]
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
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

		
		DECLARE @Datebefore varchar(100)='';
		DECLARE @EndDateBeforeaDay Datetime=NULL

		-- Prepare HTML
		CREATE TABLE #FinalUrl (ChartUrl VARCHAR(4000));
		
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
		EXEC Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1 @Datebefore ,@EndDate,@Type,@LocationID

		----InterviewsVsInterviewsGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID

		----HiresVsHiresGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_HiresVsHiresGoal_Trend_Chart_Url1 @Datebefore,@EndDate,@Type,@LocationID


		SELECT * FROM #FinalUrl
 
		DROP TABLE #FinalUrl
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


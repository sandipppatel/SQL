


CREATE PROCEDURE [usp_Service_AdminHeader_Trend_Chart_Url_NewClient]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-Sept-2023
	-- Description	: graph url from email CAB ID : 9893
	--Parameters	: Exec [usp_Service_AdminHeader_Trend_Chart_Url_New_Client] '2019/09/05','2019/09/05',1,1 	
	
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
		EXEC Beta_usp_Service_SubmissionVsSubmissionGoal_Trend_Chart_Url1_NewClient @Datebefore ,@EndDate,@Type,@LocationID

		----InterviewsVsInterviewsGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_InterviewVsInterviewGoal_Trend_Chart_Url1_NewClient @Datebefore,@EndDate,@Type,@LocationID

		----HiresVsHiresGoal
		insert INTO #FinalUrl
		EXEC Beta_usp_Service_HiresVsHiresGoal_Trend_Chart_Url1_NewClient @Datebefore,@EndDate,@Type,@LocationID


		SELECT * FROM #FinalUrl
 
		DROP TABLE #FinalUrl
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO




CREATE PROCEDURE [dbo].[usp_SA_Service_RequirementStatisticReport]
/*
Author		: Brijesh Dixit
Updated On	: 10/04/2025
Description : Get Requirement Statistics Report ....Replicated from SA
Parameters	: Exec [usp_SA_Service_RequirementStatisticReport] 34
*/
(
	@JobType int = 0
	)
AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON
		
		declare @dt datetime = getdate()

		Declare @StartDateCurr DATETIME = NULL 
				,@EndDateCurr DATETIME =  NULL
				,@StartDatePrev DATETIME = NULL 
				,@EndDatePrev DATETIME =  NULL
		IF(@JobType = 86) -- Monthly
		BEGIN
			Set @StartDateCurr = DATEADD(MONTH,-1,@dt)
			Set @EndDateCurr = DATEADD(DAY,-1,@dt)
			Set @StartDatePrev = DATEADD(YEAR,-1,DATEADD(MONTH,-1,@dt))
			Set @EndDatePrev = DATEADD(YEAR,-1,DATEADD(Day,-1,@dt))
		END
		Else IF(@JobType = 87)   -- Quarterly
		BEGIN
			Set @StartDateCurr = DATEADD(MONTH,-3,@dt)
			Set @EndDateCurr = DATEADD(DAY,-1,@dt)
			Set @StartDatePrev = DATEADD(YEAR,-1,DATEADD(MONTH,-3,@dt))
			Set @EndDatePrev = DATEADD(YEAR,-1,DATEADD(Day,-1,@dt))
		END
		Else IF(@JobType = 88)   -- Yearly
		BEGIN
			Set @StartDateCurr = DATEADD(YEAR,-1,@dt)
			Set @EndDateCurr = DATEADD(DAY,-1,@dt)
			Set @StartDatePrev = DATEADD(YEAR,-1,DATEADD(YEAR,-1,@dt))
			Set @EndDatePrev = DATEADD(YEAR,-1,DATEADD(Day,-1,@dt))
		END
		Else -- else
		BEGIN
			Set @StartDateCurr = DATEADD(DAY,-1,@dt)
			Set @EndDateCurr = DATEADD(DAY,-1,@dt)
			Set @StartDatePrev = DATEADD(DAY,-1,DATEADD(YEAR,-1,@dt))
			Set @EndDatePrev = DATEADD(DAY,-1,DATEADD(YEAR,-1,@dt))
		END
		
			EXEC Usp_SA_Report_RequirementStatistics 1,20000,0,0,@StartDatePrev,@EndDatePrev
			EXEC Usp_SA_Report_RequirementStatistics 1,20000,0,0,@StartDateCurr,@EndDateCurr
	
		  
		SET NOCOUNT OFF
	END TRY
		
	BEGIN CATCH
		EXEC uspErrorHandling
		
	END CATCH;
END

GO


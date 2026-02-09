


CREATE PROCEDURE [usp_Get_ReqVsSubWeeklyTrend]
	-- =============================================
	-- Author		: Nehal Thakkar
	-- Create date	: 2nd June 2016
	-- Description	: Procedure shows weekly trend for number of requirement log versus
	--			    submission for the current week.
	--Parameters	: Exec [usp_Get_ReqVsSubWeeklyTrend] 				   
	-- Modified By	: Haresh Kyada
	-- DESC			: trend chart for all admin header tile
	--				: day/week/month/year
	-- =============================================
	--@StartDate Datetime=NULL
	--,@EndDate Datetime=NULL
	--,@Type INT= -1
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

	   ----[Current Week Start - Monday]	 
	   DECLARE @StartDate AS DATE = dateadd(day,-180,getdate())--  CAST(DATEADD(dd, 1-(DATEPART(dw, GETDATE())), GETDATE()) AS DATE)

	   ----[Current Week End - Friday or lets say today is thrusday then 'Thursday']
	   DECLARE @EndDate AS DATE = CAST(DATEADD(dd, 6-(DATEPART(dw, GETDATE())), GETDATE()) AS DATE)

	   ;with 
			 REQCOUNT as (
				SELECT 
				    COUNT(rm.RequirementID) As RequirementCount,
				    DATEpart(dw, CAST(RM.CreatedDate AS DATE)) DayofWkNum,
				    MAX(RM.CreatedDate) as dated
				FROM RequirementMaster RM
				WHERE CAST(RM.CreatedDate AS DATE) 
					   BETWEEN  CAST(ISNULL(@StartDate, RM.CreatedDate) AS DATE)
					   AND CAST(ISNULL(@EndDate, RM.CreatedDate) AS DATE)
				GROUP BY DATEpart(dw, CAST(RM.CreatedDate AS DATE))
				),
					
			 SUBCOUNT as (
				SELECT
				    COUNT(SM.SubmissionID) As SubmissionCount,
				    DATEpart(dw,CAST(MS.ActionTakenDate AS DATE)) DayofWkNum,
				   MAX(MS.ActionTakenDate) as dated
				FROM MultipleSelection AS MS WITH (NOLOCK)
				    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				    INNER JOIN dbo.UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
				    INNER JOIN dbo.Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
				    INNER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
				WHERE MS.ActionTaken = 3
					   AND SM.SubmissionStatus = 2
					   AND SS.ActionID >= 3
					   AND SS.ActionID Not IN (8,9,10)
					   AND CAST(MS.ActionTakenDate AS DATE) 
					   BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
					   AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
				GROUP BY DATEpart(dw, CAST(MS.ActionTakenDate AS DATE))
				)

----------------------Executing Main query---------------------------------
				Select * from (
				SELECT 0 RequirementCount, 0 SubmissionCount, 'Sunday' WeekDays ,@StartDate as  Dated
				union
				SELECT REQCOUNT.RequirementCount,
					   SUBCOUNT.SubmissionCount,
				    CASE 
					   WHEN SUBCOUNT.DayofWkNum = 2 THEN 'Monday'
					   WHEN SUBCOUNT.DayofWkNum = 3 THEN 'Tuesday'
					   WHEN SUBCOUNT.DayofWkNum = 4 THEN 'Wednesday'
					   WHEN SUBCOUNT.DayofWkNum = 5 THEN 'Thursday'
					   WHEN SUBCOUNT.DayofWkNum = 6 THEN 'Friday'
				    END As WeekDays,
				    SUBCOUNT.Dated
				FROM SUBCOUNT
				    INNER JOIN REQCOUNT ON REQCOUNT.DayofWkNum = SUBCOUNT.DayofWkNum
				) X
			ORDER BY X.Dated ASC
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


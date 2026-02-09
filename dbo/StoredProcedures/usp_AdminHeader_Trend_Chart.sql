




CREATE PROCEDURE [usp_AdminHeader_Trend_Chart]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 10th Apr 2017
	-- Description	: Procedure shows weekly trend for number of requirement log versus
	--			    submission,interview,hire for the based on date.
	--Parameters	: Exec [usp_AdminHeader_Trend_Chart] '05/01/2017','05/31/2017',1,1 				   
	-- =============================================
	-- Change History 
	--	No		Date		Author			Desc
	--	1		17/05/2017	Haresh Kyada	Display previous year data when selection mode in month
			
	@StartDate Datetime=NULL
	,@EndDate Datetime=NULL
	,@Type INT= -1
	,@LocationID int=0
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;

	   --Set @StartDate='01/01/2015'
	   --set @EndDate='12/31/2015'
	   --set @Type=5
	   --set @LocationID=1
		--set previous year same date 
		DECLARE @year int;
		DECLARE @week int;
		DECLARE @PYearStartDate datetime,@PYearEndDate datetime;

		IF @Type = 0 
		BEGIN
			SET @Type = 1
		END

		--DAYS
		IF @Type=1 
			BEGIN				
				SET @PYearStartDate=DATEADD (DAY, -1, @StartDate)
				SET @PYearEndDate=DATEADD (DAY, -1, @EndDate)				
			END		
		ELSE IF @Type=2 --WEEKS
			BEGIN
				SET @year = DATEPART(year,@StartDate)-1;		
				SET @week = DATEPART( wk, @StartDate);
				SET @PYearStartDate=dateadd (week, @week, dateadd (year, @year-1900, 0)) - 4 -
					 datepart(dw, dateadd (week, @week, dateadd (year, @year-1900, 0)) - 4) + 1

				SET @PYearEndDate=dateadd(day,6,@PYearStartDate )				
			END
			--quater and year
		ELSE IF @Type=5  or @Type=4 or @Type=3
			BEGIN
				SET @PYearStartDate=dateadd (year, -1, @StartDate)
				SET @PYearEndDate=dateadd (year, -1, @EndDate)				
			END

		--set default time with end date 
		SET @PYearEndDate=DATEADD(ms, 86399997, @PYearEndDate)
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)
			--DECLARE @LocationID INT  = 0
		

			--SET DEFAULT VARIABLE
			IF @LocationID = 0 OR @LocationID IS NULL	
					BEGIN
						SET @LocationID = 1
					END;	
		
			--DELETE TEMP IF EXISTS
			IF OBJECT_ID('tempdb..#DateRange') IS NOT NULL
				BEGIN
					DROP TABLE #DateRange
				END 
		
		
			IF OBJECT_ID('tempdb..#ReqCount') IS NOT NULL
				BEGIN
					DROP TABLE #ReqCount
				END 
		
			IF OBJECT_ID('tempdb..#SubCount') IS NOT NULL
				BEGIN
					DROP TABLE #SubCount
				END 
			IF OBJECT_ID('tempdb..#InterviewCount') IS NOT NULL
				BEGIN
					DROP TABLE #InterviewCount
				END 
			IF OBJECT_ID('tempdb..#HiredCount') IS NOT NULL
				BEGIN
					DROP TABLE #HiredCount
				END 
			--TEMP TABLE TO STORE RECORD 
			CREATE TABLE #DateRange (DateColumn DATE,DayNumber INT,WeekNumber INT,Months INT,Years INT)
			CREATE TABLE #ReqCount (CreationDate DATE,Cnt INT)
			CREATE TABLE #SubCount (ActionDate DATE,Cnt INT)
			CREATE TABLE #InterviewCount (ActionDate DATE,Cnt INT)
			CREATE TABLE #HiredCount (ActionDate DATE,Cnt INT)
		
			--DATE RANGE FIXED BASED ON STARTDATE AND ENDDATE
			;with 
			DateRange as(
					select dt=dateadd(dd, 0, @startDate)
				  where case when @Type = 1 then  dateadd(dd, 0, @startDate)  else dateadd(dd, 1, @startDate)  end <= @endDate
				  union all
				  select dateadd(dd, 1, dt)
				  from dateRange
				  where dateadd(dd, 1, dt) <=@endDate-- case when @endDate>GETDATE() then getdate()else @endDate end
				  ),
				  PreviousYearRange as(
					select dt=dateadd(dd, 0, @PYearStartDate)
				  where case when @Type = 1 then  dateadd(dd, 0, @PYearStartDate)  else dateadd(dd, 1, @PYearStartDate)  end<= @PYearEndDate
				  union all
				  select dateadd(dd, 1, dt)
				  from PreviousYearRange
				  where dateadd(dd, 1, dt) <=@PYearEndDate-- case when @PYearEndDate>GETDATE() then getdate()else @PYearEndDate end
			 
				  )
			  
			INSERT  INTO #DateRange
			SELECT dt,DATEPART( DAY, Dt)as DayNumber,DATEPART( wk, Dt)as WeekNumber,DATEPART(MONTH,dt) as Months
			,DATEPART(YEAR,dt)
			FROM DateRange  
			union 
				  SELECT dt,DATEPART( DAY, Dt)as DayNumber,DATEPART( wk, Dt)as WeekNumber,DATEPART(MONTH,dt) as Months
			,DATEPART(YEAR,dt)
			FROM PreviousYearRange OPTION (MAXRECURSION 500)
		
			--select * from #DateRange
			--REQUIREMENT COUNT
			Insert Into #ReqCount
			SELECT 	MAX(CONVERT(DATE,RM.CreatedDate)),
					COUNT(rm.RequirementID)
							FROM RequirementMaster RM
							WHERE (RM.CreatedDate>=@PYearStartDate
								AND RM.CreatedDate<=@PYearEndDate
								   OR RM.CreatedDate >=@StartDate
								   AND RM.CreatedDate<=@EndDate)
							GROUP  BY cast(RM.CreatedDate  as DATE)
						
		
			--SUBMISSION COUNT
			Insert Into #SubCount
			SELECT  MAX(CONVERT(DATE,MS.ActionTakenDate)),
					COUNT(ms.MultipleSelectionID)
			FROM MultipleSelection AS MS WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
								ON SS.SelectionID = MS.SelectionID
							INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
								ON ST.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
								ON SM.SubmissionID = ST.SubmissionID
							inner join UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
							WHERE MS.ActionTaken = 3
								AND SM.SubmissionStatus = 2
								--AND SS.ActionID Not IN (8,9,10)
								AND SS.ActionID >= 3
								AND (MS.ActionTakenDate>=@PYearStartDate
										AND MS.ActionTakenDate<=@PYearEndDate
									OR MS.ActionTakenDate >=@StartDate
										AND MS.ActionTakenDate<=@EndDate)		
								--CAST( MS.ActionTakenDate AS DATE) 
								--	BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
								--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 
								AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))
								GROUP  BY cast(MS.ActionTakenDate as DATE)
		
			--INTERVIEW COUNT
			Insert Into #InterviewCount
			SELECT  MAX(CONVERT(DATE,MS.ActionTakenDate)),
					COUNT(ms.MultipleSelectionID)
				 FROM MultipleSelection MS WITH (NOLOCK) 
							inner join SingleSelection SS WITH (NOLOCK) on ss.SelectionID=MS.SelectionID
							inner join Selection S WITH (NOLOCK) on S.SelectionID=Ms.SelectionID
							INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
							INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK) ON IRM.InterviewResultID= IM.InterviewResultID
							inner Join CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
							inner join RequirementMaster RM  WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
							inner join UserMaster UM WITH (NOLOCK)on um.UserID=Ms.UserID				
						WHERE (MS.ActionTaken>= 5)
						AND (MS.ActionTaken NOT IN (8,9,10))
						AND (MS.ActionTakenDate>=@PYearStartDate
										AND MS.ActionTakenDate<=@PYearEndDate
									OR MS.ActionTakenDate >=@StartDate
										AND MS.ActionTakenDate<=@EndDate)
							--AND CAST( MS.ActionTakenDate AS DATE) 
							--	BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
							--		AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)			 		
						AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))
						GROUP  BY cast(MS.ActionTakenDate as DATE)			
		
		
			--HIRED COUNT
			Insert Into #HiredCount
			SELECT  MAX(CONVERT(DATE,isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate))),
					COUNT(ms.MultipleSelectionID)
				FROM MultipleSelection MS WITH (NOLOCK) 
							INNER JOIN SingleSelection SS WITH (NOLOCK) on ss.SelectionID=Ms.SelectionID
							INNER JOIN Selection S WITH (NOLOCK)		on S.SelectionID=Ms.SelectionID
							INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) 	ON OAT.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
							INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID= OAM.HiringStatusID
							INNER JOIN CandidateMaster CM WITH (NOLOCK) on S.CandidateID=CM.CandidateID
							INNER JOIN RequirementMaster RM WITH (NOLOCK) on S.RequirementID=RM.RequirementID	
							INNER JOIN UserMaster UM WITH (NOLOCK)on um.UserID=Ms.UserID
							INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							LEFT OUTER JOIN Employment E WITH (NOLOCK) on EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
							LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID				
							WHERE 
								--CAST( isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE) 
								--	BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
								--	AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)	


							(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)>=@PYearStartDate
									AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)<=@PYearEndDate
									OR isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) >=@StartDate
									AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)<=@EndDate)


							AND OAM.HiringStatusID = 2
							AND SS.ActionID =  7 								
							AND Ms.ActionTaken = 7		 		
							AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))
							AND RM.ClientID <> 110
							GROUP  BY cast(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) as DATE)
			--select * from #ReqCount
			--Select * from #SubCount
			--select * from #DateRange
			--select * from #HiredCount
			--SELECT @StartDate,@EndDate,@PYearStartDate,@PYearEndDate
		
			--SELECT DATA BASED ON TYPE DAYS/MONTH/YEAR
			--Days
			--Select Axis=DayNumber
			--			,Months
			--			,Years=DATEPART(YEAR,DateColumn)
			--			,Label=CONVERT(VARCHAR(12), DateColumn, 107) 
			--			,ReqCount=(isnull(rc.cnt,0))
			--			,SubmissionCount =(isnull(sc.cnt,0))
			--			,InterviewCount =(isnull(ic.cnt,0))
			--			,HiredCount =(isnull(hc.cnt,0))
			--			FROM #DateRange dt 
			--			LEFT JOIN  #ReqCount rc on rc.CreationDate=dt.DateColumn
			--			LEFT JOIN  #SubCount sc on sc.ActionDate=dt.DateColumn
			--			LEFT JOIN  #InterviewCount ic on ic.ActionDate=dt.DateColumn
			--			LEFT JOIN  #HiredCount hc on hc.ActionDate=dt.DateColumn
			--			--GROUP BY DayNumber,CONVERT(VARCHAR(12), DateColumn, 107),Months 
			--			--,DATEPART(YEAR,DateColumn)
			--			ORDER BY Years,Months,DayNumber ASC

			if @Type=1
				begin
					Select Axis=DayNumber
						,Months
						,Years=DATEPART(YEAR,DateColumn)
						,Label=CONVERT(VARCHAR(12), DateColumn, 107) 
						,ReqCount=sum(isnull(rc.cnt,0))
						,SubmissionCount =sum(isnull(sc.cnt,0))
						,InterviewCount =sum(isnull(ic.cnt,0))
						,HiredCount =sum(isnull(hc.cnt,0))
						FROM #DateRange dt 
						LEFT JOIN  #ReqCount rc on rc.CreationDate=dt.DateColumn
						LEFT JOIN  #SubCount sc on sc.ActionDate=dt.DateColumn
						LEFT JOIN  #InterviewCount ic on ic.ActionDate=dt.DateColumn
						LEFT JOIN  #HiredCount hc on hc.ActionDate=dt.DateColumn
						GROUP BY DayNumber,CONVERT(VARCHAR(12), DateColumn, 107),Months 
						,DATEPART(YEAR,DateColumn)
						ORDER BY Years,Months,DayNumber ASC
				end
			--WEEK
			else if @Type=2
				begin
					Select Axis=DayNumber
						,Months
						,Years=DATEPART(YEAR,DateColumn)
						,Label=CONVERT(VARCHAR(12), DateColumn, 107) 
						,ReqCount=sum(isnull(rc.cnt,0))
						,SubmissionCount =sum(isnull(sc.cnt,0))
						,InterviewCount =sum(isnull(ic.cnt,0))
						,HiredCount =sum(isnull(hc.cnt,0))
						FROM #DateRange dt 
						LEFT JOIN  #ReqCount rc on rc.CreationDate=dt.DateColumn
						LEFT JOIN  #SubCount sc on sc.ActionDate=dt.DateColumn
						LEFT JOIN  #InterviewCount ic on ic.ActionDate=dt.DateColumn
						LEFT JOIN  #HiredCount hc on hc.ActionDate=dt.DateColumn
						GROUP BY DayNumber,CONVERT(VARCHAR(12), DateColumn, 107),Months 
						,DATEPART(YEAR,DateColumn)
						ORDER BY Years,Months,DayNumber ASC
				end
			--Months
			else if @Type=3
				begin
					Select Axis=WeekNumber
						--,Label=MIN(CONVERT(VARCHAR(12), DateColumn, 107))
						,Label=convert(varchar(6), dateadd(dd, - datepart(dw, MIN(CONVERT(VARCHAR(12), DateColumn, 107))) + 1, MIN(CONVERT(VARCHAR(12), DateColumn, 107))), 107)
						+'-' +convert(varchar(6), dateadd(dd, - datepart(dw, MIN(CONVERT(VARCHAR(12), DateColumn, 107))) + 7, MIN(CONVERT(VARCHAR(12), DateColumn, 107))), 107)
						 ,Years=DATEPART(YEAR,DateColumn)
						,ReqCount=sum(isnull(rc.cnt,0))
						,ReqCount=sum(isnull(rc.cnt,0))
						,SubmissionCount =sum(isnull(sc.cnt,0))
						,InterviewCount =sum(isnull(ic.cnt,0))
						,HiredCount =sum(isnull(hc.cnt,0))
						FROM #DateRange dt 
						LEFT JOIN  #ReqCount rc on rc.CreationDate=dt.DateColumn
						LEFT JOIN  #SubCount sc on sc.ActionDate=dt.DateColumn
						LEFT JOIN  #InterviewCount ic on ic.ActionDate=dt.DateColumn
						LEFT JOIN  #HiredCount hc on hc.ActionDate=dt.DateColumn
						GROUP BY WeekNumber
						,DATEPART(YEAR,DateColumn)
						--,CONVERT(VARCHAR(12), DateColumn, 107) 
				end
			--Years
			else if @Type=5 or @Type=4
				begin
					Select Months as Axis
						,Label=LEFT(DATENAME(MONTH, DateColumn), 3)
						,Years=DATEPART(YEAR,DateColumn)
						,ReqCount=sum(isnull(rc.cnt,0))
						,SubmissionCount =sum(isnull(sc.cnt,0))
						,InterviewCount =sum(isnull(ic.cnt,0))
						,HiredCount =sum(isnull(hc.cnt,0))
						FROM #DateRange dt 
						LEFT JOIN  #ReqCount rc on rc.CreationDate=dt.DateColumn
						LEFT JOIN  #SubCount sc on sc.ActionDate=dt.DateColumn
						LEFT JOIN  #InterviewCount ic on ic.ActionDate=dt.DateColumn
						LEFT JOIN  #HiredCount hc on hc.ActionDate=dt.DateColumn
						GROUP BY Months
								,LEFT(DATENAME(MONTH, DateColumn), 3) 
								,DATEPART(YEAR,DateColumn)
						ORDER BY Years,Axis ASC
				end
		
			DROP TABLE #DateRange
			DROP TABLE #ReqCount
			DROP TABLE #SubCount
			DROP TABLE #InterviewCount
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


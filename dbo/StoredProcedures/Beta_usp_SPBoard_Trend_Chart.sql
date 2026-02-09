

CREATE PROCEDURE [Beta_usp_SPBoard_Trend_Chart]
-- =============================================
-- Author		: Nehal Thakkar
-- Create date	: 06/28/2022
-- Description	: Procedure shows weekly trend for number of requirement log versus
--			    submission,interview,hire for the based on date.
--Parameters	: Exec [Beta_usp_SPBoard_Trend_Chart] '2022-01-01','2022-01-31',2,1,0,1,0,1078,0,'""','""',0,0
--DECLARE 	   
-- =============================================
@CompanyID int=1
,@TypeRange INT= 9
,@StartDate Datetime = null --'2023-01-01'
,@EndDate Datetime = null --'2023-12-31'
,@IsPreviousCompare BIT=0
,@udtAllREQparam [dbo].[AllRequirementIDsType]   readonly
AS
BEGIN
	BEGIN TRY
	   SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		CREATE TABLE #AllReqIDs(RequirementID INT);
		INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);

		CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]
				ON #AllReqIDs ([RequirementID]);

		DECLARE @PrvStartDate datetime, @PrvEndDate datetime;

		DECLARE @CurrentQuarter VARCHAR(15)
		DECLARE @PrvYearQuarter VARCHAR(15)
		
		DECLARE @PastStartDate datetime, @PastEndDate datetime;
		DECLARE @PastQuarter VARCHAR(15)

		IF @TypeRange = 1 OR @TypeRange = 2 -- DAY & YESTERDAY
			BEGIN				
				SET @PrvStartDate = DATEADD (DAY, -1, @StartDate)
				SET @PrvEndDate = DATEADD (DAY, -1, @EndDate)				
			END		
		ELSE IF  @TypeRange = 3 OR @TypeRange = 4 -- WEEKS
			BEGIN
				DECLARE @PrvYEAR int;
				DECLARE @PrvYearWEEK int;
				
				SET @PrvYEAR = DATEPART(year, @StartDate)-1;		
				SET @PrvYearWEEK = DATEPART(wk, @StartDate);

				SET @PrvStartDate = dateadd (week, @PrvYearWEEK, dateadd (year, @PrvYEAR-1900, 0)) - 4 -
									datepart(dw, dateadd (week, @PrvYearWEEK, dateadd (year, @PrvYEAR-1900, 0)) - 4) + 1
				SET @PrvEndDate	= dateadd(day, 6, @PrvStartDate)	

				SELECT @CurrentQuarter= LEFT(DATENAME(MONTH, @StartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @StartDate))))
					+'-'+ltrim(rtrim(str(DATEPART(year,@StartDate))))

				SELECT @PrvYearQuarter = LEFT(DATENAME(MONTH, @PrvStartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @PYearStartDate))))
										+'-'+ltrim(rtrim(str(DATEPART(YEAR, @PrvStartDate))))

				IF(@IsPreviousCompare=1)
					BEGIN
						SET @PastStartDate=DATEADD(DAY, -6-DATEPART(WEEKDAY, @StartDate), @StartDate)
						SET @PastEndDate=DATEADD(DAY,  0-DATEPART(WEEKDAY, @StartDate), @StartDate)

						SELECT @PastQuarter = LEFT(DATENAME(MONTH, @PastStartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @PastStartDate))))
												+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PastStartDate))))
					END
			END
		--5,6 - Months	--7,8 - Quarters	--9,10 - Years
		ELSE IF @TypeRange = 5 OR @TypeRange = 6 OR @TypeRange = 7 OR @TypeRange = 8 OR @TypeRange = 9 OR @TypeRange = 10
			BEGIN
				SET @PrvStartDate=dateadd (year, -1, @StartDate)
				SET @PrvEndDate=dateadd (year, -1, @EndDate)				
				
				IF(@TypeRange = 7 OR @TypeRange = 8) --Quarters
					BEGIN
						SELECT @CurrentQuarter = CASE DATEPART(QUARTER, @StartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
												+'-'+ltrim(rtrim(str(DATEPART(year,@StartDate))))

						SELECT @PrvYearQuarter = CASE DATEPART(QUARTER, @PrvStartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
												+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PrvStartDate))))
					END
				ELSE IF(@TypeRange = 9 OR @TypeRange = 10) --Years
					BEGIN
						SELECT @CurrentQuarter = ltrim(rtrim(str(DATEPART(year,@StartDate))))

						SELECT @PrvYearQuarter = ltrim(rtrim(str(DATEPART(YEAR,@PrvStartDate))))
					END
					
				IF (@IsPreviousCompare=1 AND (@TypeRange = 7 OR @TypeRange = 8))
					BEGIN
						SET @PastStartDate=DATEADD(qq, DATEDIFF(qq, 0,@StartDate) - 1, 0)-- First day of last quarter
						SET @PastEndDate=DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, @StartDate), 0))-- Last day of last quarter
						
						SELECT @PastQuarter = CASE DATEPART(QUARTER, @PastStartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
						+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PastStartDate))))

					END
				ELSE IF (@IsPreviousCompare=1 AND (@TypeRange = 5 OR @TypeRange = 6))
					BEGIN
						SET @PastStartDate=DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) -- First day of previous month
						SET @PastEndDate=DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) --Last Day of previous month
					END
			END

		
		--set default time with end date 
		SET @PrvEndDate = DATEADD(ms, 86399997, @PrvEndDate)
		SET @EndDate = DATEADD(ms, 86399997,@EndDate)
		SET @PastEndDate = DATEADD(ms, 86399997,@PastEndDate)
		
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
		IF OBJECT_ID('tempdb..#DateRangeAHead') IS NOT NULL
			BEGIN
				DROP TABLE #DateRangeAHead
			END 
			
		--TEMP TABLE TO STORE RECORD 
		CREATE TABLE #DateRange (DateColumn DATE,DayNumber INT,WeekNumber INT,Months INT,Years INT)
		CREATE TABLE #DateRangeAHead (DateColumn DATE,DayNumber INT,WeekNumber INT,Months INT,Years INT)
		CREATE TABLE #ReqCount (CreationDate DATE,Cnt INT,OpenPos int)
		CREATE TABLE #SubCount (ActionDate DATE,Cnt INT)
		CREATE TABLE #InterviewCount (ActionDate DATE,Cnt INT)
		CREATE TABLE #HiredCount (ActionDate DATE,Cnt INT)
		
		--DATE RANGE FIXED BASED ON STARTDATE AND ENDDATE
 
		;with 
			DateRange AS(
					SELECT DT=DATEADD(dd, 0, @startDate)
						WHERE CASE WHEN @TypeRange = 1 OR @TypeRange = 2 THEN  DATEADD(dd, 0, @startDate)  ELSE DATEADD(dd, 1, @startDate)  END <= @endDate
				  UNION ALL
					SELECT DATEADD(dd, 1, dt)
					FROM dateRange
					WHERE dateadd(dd, 1, dt) <= @endDate
				  ),
				  PreviousYearRange AS(
					SELECT DT=DATEADD(dd, 0, @PrvStartDate)
						WHERE CASE WHEN @TypeRange = 1 OR @TypeRange = 2 THEN  DATEADD(dd, 0, @PrvStartDate)  ELSE DATEADD(dd, 1, @PrvStartDate)  END<= @PrvEndDate
					UNION ALL
				  SELECT DATEADD(dd, 1, dt)
				  FROM PreviousYearRange
				  WHERE DATEADD(dd, 1, dt) <= @PrvEndDate
			 	  ),
			 PreviousPastRange AS(
					SELECT DT=DATEADD(dd, 0, @PastStartDate)
						WHERE CASE WHEN @TypeRange = 1 OR @TypeRange = 2 THEN  DATEADD(dd, 0, @PastStartDate)  ELSE DATEADD(dd, 1, @PastStartDate) END <= @PastEndDate
					UNION ALL
				  SELECT DATEADD(dd, 1, dt)
				  FROM PreviousPastRange
				  WHERE DATEADD(dd, 1, dt) <=@PastEndDate
			 	  )
			  
			INSERT  INTO #DateRange
			SELECT dt,DATEPART( DAY, Dt)AS DayNumber,DATEPART( wk, Dt)AS WeekNumber,DATEPART(MONTH,dt) AS Months,DATEPART(YEAR,dt)
				FROM DateRange  
			UNION 
			SELECT dt,DATEPART( DAY, Dt)AS DayNumber,DATEPART( wk, Dt)AS WeekNumber,DATEPART(MONTH,dt) AS Months
				,DATEPART(YEAR,dt)
			FROM PreviousYearRange 
			UNION
			SELECT dt,DATEPART( DAY, Dt)AS DayNumber,DATEPART( wk, Dt)AS WeekNumber,DATEPART(MONTH,dt) AS Months
				,DATEPART(YEAR,dt)
			FROM PreviousPastRange OPTION (MAXRECURSION 500)
		 
		;with 
			DateRange AS(
					SELECT DT = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 0, @startDate)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 0, @startDate)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 0, @startDate) end  
					UNION ALL
					SELECT dt = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 1, dt)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 1, dt)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 1, dt) end
					FROM dateRange
					WHERE dt <= DATEADD(dd, -1, @endDate) 
				  ) 
				  ,PreviousYearRange AS(
					 
				  	SELECT DT = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 0, @PrvStartDate)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 0, @PrvStartDate)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 0, @PrvStartDate) end  
					UNION ALL
					SELECT dt = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 1, dt)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 1, dt)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 1, dt) end
					FROM PreviousYearRange
					WHERE dt <= DATEADD(dd, -1, @PrvEndDate) 



			 	  ),
			 PreviousPastRange AS( 
				  	 
				  	SELECT DT = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 0, @PastStartDate)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 0, @PastStartDate)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 0, @PastStartDate) end  
					UNION ALL
					SELECT dt = CASE WHEN @TypeRange in ( 1,2)  THEN  DATEADD(dd, 1, dt)
								WHEN @TypeRange in (3, 4, 5, 6) THEN  DATEADD(wk, 1, dt)
								WHEN @TypeRange in (7, 8, 9, 10) THEN  DATEADD(mm, 1, dt) end
					FROM PreviousPastRange
					WHERE dt <= DATEADD(dd, -1, @PastEndDate) 

			 	  )
			INSERT  INTO #DateRangeAHead 
			SELECT dt,DATEPART( DAY, Dt) AS DayNumber,DATEPART( wk, Dt) AS WeekNumber,DATEPART(MONTH,dt) AS Months,DATEPART(YEAR,dt)
				FROM DateRange  
				Where dt <= DATEADD(dd, -1, @endDate) 
			UNION 
			SELECT dt,DATEPART( DAY, Dt) AS DayNumber,DATEPART( wk, Dt) AS WeekNumber,DATEPART(MONTH,dt) AS Months
				,DATEPART(YEAR,dt)
			FROM PreviousYearRange Where dt <= DATEADD(dd, -1, @PrvEndDate) 
			UNION
			SELECT dt,DATEPART( DAY, Dt) AS DayNumber,DATEPART( wk, Dt) AS WeekNumber,DATEPART(MONTH,dt) AS Months
				,DATEPART(YEAR,dt)
			FROM PreviousPastRange  Where dt <= DATEADD(dd, -1, @PastEndDate) 
			OPTION (MAXRECURSION 500)
			



			--select * from #DateRange
			--REQUIREMENT COUNT
			INSERT INTO #ReqCount
			SELECT 	
				MAX(CONVERT(DATE,RM.CreatedDate))
				,COUNT(RM.RequirementID)
				,SUM(ISNULL(RM.PositionsOpened,1))
			FROM RequirementMaster RM
				INNER JOIN #AllReqIDs CAR ON CAR.RequirementID = RM.RequirementID
			WHERE ((RM.CreatedDate >= @PrvStartDate
				AND RM.CreatedDate <= @PrvEndDate
				OR RM.CreatedDate >= @StartDate
				AND RM.CreatedDate <= @EndDate)
				OR (@IsPreviousCompare=1 AND  RM.CreatedDate >= @PastStartDate AND  RM.CreatedDate <= @PastEndDate))
			GROUP BY CAST(RM.CreatedDate  as DATE)

			--SUBMISSION COUNT
			INSERT INTO #SubCount
			SELECT 
				MAX(vws.ActionTakenDate)
				,COUNT(vws.MultipleSelectionID)
			FROM [dbo].[VW_Submission] vws
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
			WHERE vws.SubmissionStatus = 2
				AND (( @IsPreviousCompare = 0   and vws.ActionTakenDate >= CAST(@PrvStartDate AS DATE)
						AND vws.ActionTakenDate <= CAST(@PrvEndDate AS DATE)
						OR vws.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vws.ActionTakenDate <= CAST(@EndDate AS DATE))
						OR (@IsPreviousCompare=1 
								AND vws.ActionTakenDate >= CAST(@PastStartDate AS DATE)
								AND vws.ActionTakenDate <= CAST(@PastEndDate AS DATE))		
					)
			GROUP  BY cast(vws.ActionTakenDate as DATE)





			--INTERVIEW COUNT
			INSERT INTO #InterviewCount
			SELECT
				MAX(vwin.ActionTakenDate)
				,COUNT(vwin.MultipleSelectionID)
			FROM [dbo].[VW_Interview] vwin
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwin.RequirementID
			WHERE ((@IsPreviousCompare = 0 and  vwin.ActionTakenDate >= CAST(@PrvStartDate AS DATE)
				AND vwin.ActionTakenDate <= CAST(@PrvEndDate AS DATE)
						OR vwin.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vwin.ActionTakenDate <= CAST(@EndDate AS DATE) )
						OR (@IsPreviousCompare=1 
								AND vwin.ActionTakenDate >= CAST(@PastStartDate AS DATE)
								AND vwin.ActionTakenDate <= CAST(@PastEndDate AS DATE))		
					)
			GROUP  BY cast(vwin.ActionTakenDate as DATE)
			
			--HIRED COUNT
			INSERT INTO #HiredCount
			SELECT
				MAX(vwh.ActionTakenDate)
				,COUNT(vwh.MultipleSelectionID)
			FROM [dbo].[VW_Hired] vwh
				INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
			WHERE ((@IsPreviousCompare = 0 and vwh.ActionTakenDate >= CAST(@PrvStartDate AS DATE)
						AND vwh.ActionTakenDate <= CAST(@PrvEndDate AS DATE)
						OR vwh.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vwh.ActionTakenDate <= CAST(@EndDate AS DATE))
						OR (@IsPreviousCompare=1 
								AND vwh.ActionTakenDate >= CAST(@PastStartDate AS DATE)
								AND vwh.ActionTakenDate <= CAST(@PastEndDate AS DATE))		
					)
			GROUP BY CAST(vwh.ActionTakenDate as DATE)

			IF OBJECT_ID('tempdb..#TempActiveHead') IS NOT NULL
				BEGIN
					DROP TABLE #TempActiveHead;
				END;
			CREATE TABLE #TempActiveHead
			(StartDate        DATETIME,
			 WeekNum          INT,
			 ActualWeekNumber INT,
			 Counts           INT
			);

			--Select * FROM #DateRangeAHead T;

		 
			INSERT INTO #TempActiveHead
			(StartDate,
			 WeekNum,
			 ActualWeekNumber,
			 Counts
			)
			SELECT 
				CONVERT(DATE,T.DateColumn),
				WeekNumber,
				DayNumber,
				Counts =   
				(
						SELECT COUNT(1)
						FROM [dbo].[VW_Hired] vwh WITH(NOLOCK)
							INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
							INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = vwh.CandidateID
							LEFT OUTER JOIN(
										   SELECT EmploymentOATXNID,
												  EmploymentExpectedEndDate AS EEDate,
												  ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
										   FROM EmploymentEnd
										) enddate ON enddate.EmploymentOATXNID = vwh.EmploymentOATXNID AND enddate.destrank = 1
						WHERE 
							CONVERT(VARCHAR(6), vwh.EmploymentStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, T.DateColumn), 12) 
							AND CONVERT(VARCHAR(6), EEDate, 12) > CONVERT(VARCHAR(6), CONVERT(DATE,T.DateColumn),12)
						)
			FROM #DateRangeAHead T;



		 --	Select * from #TempActiveHead


			IF @TypeRange = 1 OR @TypeRange = 2
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --IsPreviousCompare=1 AND  
								CONVERT(VARCHAR(12), DateColumn, 107) between @PrvStartDate
									AND @PrvEndDate
								AND  DATEPART(YEAR,DateColumn)=DATEPART(year,@PrvEndDate)
								THEN 
									1
								WHEN CONVERT(VARCHAR(12), DateColumn, 107) between @PastStartDate AND @PastEndDate								
									AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PastEndDate)
								THEN 
									2
								ELSE 
									3
							END
						,LabelTitle=CONVERT(VARCHAR(3),DATENAME(day,min(DateColumn)))+'-'+CONVERT(VARCHAR(3),DATENAME(month,min(DateColumn))) +'-'+ LTRIM(RTRIM(STR(DATEPART(YEAR,DateColumn))))
						,Axis=DayNumber
						,Months
						,Years=DATEPART(YEAR,DateColumn)
						,Label=CONVERT(VARCHAR(12), DateColumn, 107) 
						,ReqCount=SUM(ISNULL(rc.cnt,0))
						,OpenPos=SUM(ISNULL(rc.OpenPos,0))
						,SubmissionCount =SUM(ISNULL(sc.cnt,0))
						,InterviewCount =SUM(ISNULL(ic.cnt,0))
						,HiredCount =SUM(ISNULL(hc.cnt,0))
						,ActiveHeadCount=AVG(ACH.Counts)
					FROM #DateRange dt 
					LEFT JOIN  #ReqCount rc ON rc.CreationDate=dt.DateColumn
					LEFT JOIN  #SubCount sc ON sc.ActionDate=dt.DateColumn
					LEFT JOIN  #InterviewCount ic ON ic.ActionDate=dt.DateColumn
					LEFT JOIN  #HiredCount hc ON hc.ActionDate=dt.DateColumn

					LEFT JOIN #TempActiveHead ACH ON ACH.StartDate=dt.DateColumn
					GROUP BY DayNumber,CONVERT(VARCHAR(12), DateColumn, 107),Months ,DATEPART(YEAR,DateColumn)
					ORDER BY Years,Months,DayNumber ASC
				end
			--WEEK
			ELSE IF @TypeRange = 3 OR @TypeRange = 4
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --IsPreviousCompare=1 AND  
								CONVERT(VARCHAR(12), DateColumn, 107) between @PrvStartDate
									AND @PrvEndDate
								AND  DATEPART(YEAR,DateColumn)=DATEPART(year,@PrvEndDate)
								THEN 
									1
								WHEN  CONVERT(VARCHAR(12), DateColumn, 107) between @PastStartDate AND @PastEndDate								
									AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PastEndDate)
								THEN 
									2
								ELSE 
									3
							END
						,LabelTitle =CASE WHEN Months>=DATEPART(MONTH,@PrvStartDate) AND Months<=DATEPART(MONTH,@PrvEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PrvStartDate) 									   
							THEN 
								@PrvYearQuarter
							WHEN Months>=DATEPART(MONTH,@PastStartDate) AND Months<=DATEPART(MONTH,@PastEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PastStartDate) 									 
							THEN 
								@PastQuarter
							ELSE
								@CurrentQuarter
							END
						,Axis=DayNumber
						,Months
						,Years=DATEPART(YEAR,DateColumn)
						,Label=CONVERT(VARCHAR(12), DateColumn, 107) 
						,ReqCount=SUM(ISNULL(rc.cnt,0))
						,OpenPos=SUM(ISNULL(rc.OpenPos,0))
						,SubmissionCount =SUM(ISNULL(sc.cnt,0))
						,InterviewCount =SUM(ISNULL(ic.cnt,0))
						,HiredCount =SUM(ISNULL(hc.cnt,0))
						,ActiveHeadCount=AVG(ACH.Counts)
					FROM #DateRange dt 
					LEFT JOIN  #ReqCount rc ON rc.CreationDate=dt.DateColumn
					LEFT JOIN  #SubCount sc ON sc.ActionDate=dt.DateColumn
					LEFT JOIN  #InterviewCount ic ON ic.ActionDate=dt.DateColumn
					LEFT JOIN  #HiredCount hc ON hc.ActionDate=dt.DateColumn
					LEFT JOIN #TempActiveHead ACH ON ACH.StartDate=dt.DateColumn
					GROUP BY DayNumber,CONVERT(VARCHAR(12), DateColumn, 107),Months ,DATEPART(YEAR,DateColumn)
					ORDER BY Years,Months,DayNumber ASC
				END
			--Months
			ELSE IF @TypeRange = 5 OR @TypeRange = 6
				BEGIN
					SELECT DATEPART(MONTH,Min(DateColumn)) as Monthss
					,IsPreviousCompare=CASE WHEN --@IsPreviousCompare=1 AND  
							DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PrvStartDate) 
								AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PrvEndDate)
								AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PrvEndDate)
								THEN 
									1
								WHEN DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PastStartDate) 
									AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PastEndDate)
									AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PastEndDate)									
								THEN 
									2
								ELSE 
									3
							END	
						,LabelTitle=CONVERT(VARCHAR(3),DATENAME(month,min(DateColumn))) +'-'+ LTRIM(RTRIM(STR(DATEPART(YEAR,DateColumn))))
						,Axis=WeekNumber
						,Label=CONVERT(VARCHAR(6), DATEADD(dd, - DATEPART(dw, MIN(CONVERT(VARCHAR(12), DateColumn, 107))) + 1, MIN(CONVERT(VARCHAR(12), DateColumn, 107))), 107)
						+'-' +CONVERT(VARCHAR(6), DATEADD(dd, - DATEPART(dw, MIN(CONVERT(VARCHAR(12), DateColumn, 107))) + 7, MIN(CONVERT(VARCHAR(12), DateColumn, 107))), 107)
						 ,Years=DATEPART(YEAR,DateColumn)
						,ReqCount=SUM(ISNULL(rc.cnt,0))
						,OpenPos=SUM(ISNULL(rc.OpenPos,0))
						,SubmissionCount =SUM(ISNULL(sc.cnt,0))
						,InterviewCount =SUM(ISNULL(ic.cnt,0))
						,HiredCount =SUM(ISNULL(hc.cnt,0))
						,ActiveHeadCount=AVG(ACH.Counts)
					FROM #DateRange dt 
					LEFT JOIN  #ReqCount rc ON rc.CreationDate=dt.DateColumn
					LEFT JOIN  #SubCount sc ON sc.ActionDate=dt.DateColumn
					LEFT JOIN  #InterviewCount ic ON ic.ActionDate=dt.DateColumn
					LEFT JOIN  #HiredCount hc ON hc.ActionDate=dt.DateColumn
					LEFT JOIN #TempActiveHead ACH ON ACH.StartDate=dt.DateColumn
					GROUP BY WeekNumber,DATEPART(YEAR,DateColumn)
					,Months  
				END
			--Years
			ELSE IF @TypeRange = 7 or @TypeRange = 8 OR @TypeRange = 9 or @TypeRange = 10
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --@IsPreviousCompare=1 AND  
								DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PrvStartDate) 
								AND DATEPART(YEAR,Min(DateColumn))=DATEPART(YEAR,@PrvStartDate) 
								AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PrvEndDate)
								THEN 
									1
								WHEN DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PastStartDate) 
									AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PastEndDate)
									AND DATEPART(YEAR,Min(DateColumn))=DATEPART(YEAR,@PastStartDate) 									
								THEN 
									2
								ELSE 
									3
							END		

						,LabelTitle=CASE WHEN Months>=DATEPART(MONTH,@PrvStartDate) AND Months<=DATEPART(MONTH,@PrvEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PrvStartDate) 									   
							THEN 
								@PrvYearQuarter
							WHEN Months>=DATEPART(MONTH,@PastStartDate) AND Months<=DATEPART(MONTH,@PastEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PastStartDate) 									 
							THEN 
								@PastQuarter
							ELSE
								@CurrentQuarter
							END
						--,LabelTitle=CONVERT(VARCHAR(3),DATENAME(month,min(DateColumn))) +'-'+ LTRIM(RTRIM(STR(DATEPART(YEAR,DateColumn))))
						,Months AS Axis
						,Label=LEFT(DATENAME(MONTH, DateColumn), 3)
						,Years=DATEPART(YEAR,DateColumn)
						,ReqCount=SUM(ISNULL(rc.cnt,0))
						,OpenPos=SUM(ISNULL(rc.OpenPos,0))
						,SubmissionCount =SUM(ISNULL(sc.cnt,0))
						,InterviewCount =SUM(ISNULL(ic.cnt,0))
						,HiredCount =SUM(ISNULL(hc.cnt,0))
						,ActiveHeadCount=AVG(ACH.Counts)
					FROM #DateRange dt 
					LEFT JOIN  #ReqCount rc ON rc.CreationDate=dt.DateColumn
					LEFT JOIN  #SubCount sc ON sc.ActionDate=dt.DateColumn
					LEFT JOIN  #InterviewCount ic ON ic.ActionDate=dt.DateColumn
					LEFT JOIN  #HiredCount hc ON hc.ActionDate=dt.DateColumn
					LEFT JOIN #TempActiveHead ACH ON ACH.StartDate=dt.DateColumn
					GROUP BY Months,LEFT(DATENAME(MONTH, DateColumn), 3),DATEPART(YEAR,DateColumn)
					ORDER BY Years,Axis ASC
				END
			DROP TABLE #DateRange
			DROP TABLE #ReqCount
			DROP TABLE #SubCount
			DROP TABLE #InterviewCount

			DROP TABLE #TempActiveHead

			DROP TABLE #AllReqIDs
			DROP TABLE #DateRangeAHead
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


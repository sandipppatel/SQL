CREATE PROCEDURE[Beta_usp_AdminClub_Trend_Chart_new]
-- =============================================
-- Author		: Nehal Thakkar
-- Create date	: 01/31/2022
-- Description	: Procedure shows weekly trend for number of requirement log versus
--			    submission,interview,hire for the based on date.
--Parameters	: Exec [Beta_usp_AdminClub_Trend_Chart_new] '2022-01-01','2022-01-31',2,1,0,1,0,1078,0,'""','""',0,0
--DECLARE 	   
-- =============================================
@StartDate Datetime = null
,@EndDate Datetime = null
,@Type INT= 2
,@CompanyID int=1
,@IsPreviousCompare BIT=0

,@LocationID INT = 1
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
--Admin/Club parameter
,@ClubID INT=0
,@ClientIDs VARCHAR(2000) = NULL
,@UserIDs VARCHAR(2000) = NULL
,@RoleID INT = 0
,@MSPMasterID INT=0
AS
BEGIN
	BEGIN TRY
	   SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110

		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		--START Admin/Club parameter
		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END

		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		
		IF @UserIDs = ''
			BEGIN
				SET @UserIDs = null;
			END
		DECLARE @UserTemp TABLE (UserID INT );
		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT DISTINCT UM.UserID
				FROM UserMaster UM WITH (NOLOCK) 
					INNER JOIN RoleMaster RM WITH (NOLOCK) 
						ON RM.RoleID = UM.RoleID
				WHERE UM.CompanyID= @CompanyID
					AND (((@RoleID = 2) AND (UM.RoleID IN (2,21,29,33,34) OR  UM.userID=444)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
					OR ((@RoleID = 11) AND UM.RoleID IN (11,12,28,30))--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
					OR ((@RoleID = 14) AND UM.RoleID IN (13,14)) -- Team Leader,Assistance Team Lead
					OR ((@RoleID = 10) AND UM.RoleID IN (10,31,32,37)) --Search Associate,Sr. Search Associate,Jr. Search Associate,Search Associate Team Lead
					OR ((@RoleID=8)	AND UM.RoleID in (8,35,36))--Recruiter,Sr. Recruiter,Jr. Recruiter
					)
					AND um.IsActive=1					
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE IsActive=1	
			END

		IF @MSPMasterID=0
			BEGIN
				SET @MSPMasterID=NULL
			END
		--END

		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END

		IF @LocationID=0
			BEGIN
				SET @LocationID=1
			END

		CREATE Table #TempClientAccountRequirmentForGraph(RequirementID int)
		CREATE Table #UserByLocation(UserID int)

		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END

		INSERT INTO #TempClientAccountRequirmentForGraph
				SELECT distinct RM.RequirementID as RequirementID
				FROM RequirementMaster RM WITH(NOLOCK) 
					INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						--For Filters--
					LEFT JOIN CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					LEFT JOIN RequirementUserTxn RT WITH(NOLOCK) ON RT.RequirementID=RM.RequirementID
					LEFT JOIN RequirementAssignTxn RAT WITH(NOLOCK) ON RAT.RequirementID=RM.RequirementID
				WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
									(select RequirementID FROM RequirementAssignTxn a 
										INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
										WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1 and a.UserID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
												WHERE a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a 
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
												WHERE a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
												WHERE a.RequirementID = RM.RequirementID and a.SDMID = @LogInUserID
										union select RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
												INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
												WHERE a.RequirementID = RM.RequirementID and a.DSDID = @LogInUserID
										)
									)
								))))
							--For Filters--
					AND CM.ClubID=ISNULL(@ClubID, CM.ClubID)
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
						)
					AND CLIENT.MSPMasterID=ISNULL(@MSPMasterID,CLIENT.MSPMasterID)
					AND (((@RoleID = 0) AND (1=1)) OR ((@RoleID = 2) AND RT.AccountManager IN(SELECT UserID FROM @UserTemp)) --Account Manager,Associate Client Program Manager,Client Program Manager,Sr. Account Manager,Jr. Account Manager
						OR ((@RoleID = 11) AND RT.SDMID IN(SELECT UserID FROM @UserTemp) )  --Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
						OR ((@RoleID = 14) AND RT.TeamLead IN(SELECT UserID FROM @UserTemp)  ) -- Team Leader,Assistance Team Lead
						OR ((@RoleID=8)	AND RAT.UserID IN(SELECT UserID FROM @UserTemp) )
						)

		select * from #TempClientAccountRequirmentForGraph;

		CREATE NONCLUSTERED INDEX [IX_#TempClientAccountRequirment_ForGraph]
				ON #TempClientAccountRequirmentForGraph ([RequirementID])	

		DECLARE @year int;
		DECLARE @week int;
		DECLARE @PYearStartDate datetime,@PYearEndDate datetime;
		
		DECLARE @PastQuarterLabel VARCHAR(15)
		DECLARE @CurrentQuarterLabel VARCHAR(15)
		DECLARE @PreviousYearQuarterLabel VARCHAR(15)

		DECLARE @PastStartDate datetime,@PastEndDate datetime;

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

				SELECT @CurrentQuarterLabel= LEFT(DATENAME(MONTH, @StartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @StartDate))))
					+'-'+ltrim(rtrim(str(DATEPART(year,@StartDate))))

				SELECT @PreviousYearQuarterLabel=LEFT(DATENAME(MONTH, @PYearStartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @PYearStartDate))))
					+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PYearStartDate))))
					

				IF(@IsPreviousCompare=1)
					BEGIN
						SET @PastStartDate=DATEADD(DAY, -6-DATEPART(WEEKDAY, @StartDate), @StartDate)
						SET @PastEndDate=DATEADD(DAY,  0-DATEPART(WEEKDAY, @StartDate), @StartDate)

						SELECT @PastQuarterLabel=LEFT(DATENAME(MONTH, @PastStartDate), 3) --'Week-'+ltrim(rtrim(str(DATEPART( wk, @PastStartDate))))
						+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PastStartDate))))
					END

			END
			--quater and year
		ELSE IF @Type=5  or @Type=4 or @Type=3
			BEGIN
				SET @PYearStartDate=dateadd (year, -1, @StartDate)
				SET @PYearEndDate=dateadd (year, -1, @EndDate)				
				
				IF( @Type=4)
					BEGIN
						SELECT @CurrentQuarterLabel=CASE DATEPART(QUARTER, @StartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
						+'-'+ltrim(rtrim(str(DATEPART(year,@StartDate))))

						SELECT @PreviousYearQuarterLabel=CASE DATEPART(QUARTER, @PYearStartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
						+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PYearStartDate))))
					END
				ELSE IF(@Type=5)
					BEGIN
						SELECT @CurrentQuarterLabel=ltrim(rtrim(str(DATEPART(year,@StartDate))))

						SELECT @PreviousYearQuarterLabel=ltrim(rtrim(str(DATEPART(YEAR,@PYearStartDate))))
					END
					
				IF (@IsPreviousCompare=1 AND @Type=4)
					BEGIN
						SET @PastStartDate=DATEADD(qq, DATEDIFF(qq, 0,@StartDate) - 1, 0)-- First day of last quarter
						SET @PastEndDate=DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, @StartDate), 0))-- Last day of last quarter
						
						SELECT @PastQuarterLabel=CASE DATEPART(QUARTER, @PastStartDate)WHEN 1 THEN'Q1'WHEN 2 THEN'Q2'WHEN 3 THEN'Q3'WHEN 4 THEN'Q4'END 
						+'-'+ltrim(rtrim(str(DATEPART(YEAR,@PastStartDate))))

					END
				ELSE IF (@IsPreviousCompare=1 AND @Type=3)
					BEGIN
						SET @PastStartDate=DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) -- First day of previous month
						SET @PastEndDate=DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) --Last Day of previous month
					END
			END

		--set default time with end date 
		SET @PYearEndDate=DATEADD(ms, 86399997, @PYearEndDate)
		SET @EndDate=DATEADD(ms, 86399997,@EndDate)
		SET @PastEndDate=DATEADD(ms, 86399997,@PastEndDate)
		
		--select @PYearStartDate as PYearStartDate,@PYearEndDate as PYearEndDate,@startdate as startdate,@EndDate as EndDate
		--select @PastQuarterLabel as PAst
		--,@CurrentQuarterLabel as C
		--,@PreviousYearQuarterLabel as PC ,  @StartDate as startDate,@EndDate as EndDate,@PYearStartDate as PStartDate,@PYearEndDate as PEndDate
		--,@PastStartDate as PastStart,@PastEndDate as PastEnd
			--SET DEFAULT VARIABLE
			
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
			CREATE TABLE #ReqCount (CreationDate DATE,Cnt INT,OpenPos int)
			CREATE TABLE #SubCount (ActionDate DATE,Cnt INT)
			CREATE TABLE #InterviewCount (ActionDate DATE,Cnt INT)
			CREATE TABLE #HiredCount (ActionDate DATE,Cnt INT)
			--CREATE TABLE #AllCount (ActionDate DATE,Cnt INT) 

			--DATE RANGE FIXED BASED ON STARTDATE AND ENDDATE
			;with 
			DateRange AS(
					SELECT DT=DATEADD(dd, 0, @startDate)
						WHERE CASE WHEN @Type = 1 THEN  DATEADD(dd, 0, @startDate)  ELSE DATEADD(dd, 1, @startDate)  END <= @endDate
				  UNION ALL
					SELECT DATEADD(dd, 1, dt)
					FROM dateRange
					WHERE dateadd(dd, 1, dt) <=@endDate
				  ),
				  PreviousYearRange AS(
					SELECT DT=DATEADD(dd, 0, @PYearStartDate)
						WHERE CASE WHEN @Type = 1 THEN  DATEADD(dd, 0, @PYearStartDate)  ELSE DATEADD(dd, 1, @PYearStartDate)  END<= @PYearEndDate
					UNION ALL
				  SELECT DATEADD(dd, 1, dt)
				  FROM PreviousYearRange
				  WHERE DATEADD(dd, 1, dt) <=@PYearEndDate
			 	  ),
			 PreviousPastRange AS(
					SELECT DT=DATEADD(dd, 0, @PastStartDate)
						WHERE CASE WHEN @Type = 1 THEN  DATEADD(dd, 0, @PastStartDate)  ELSE DATEADD(dd, 1, @PastStartDate) END <= @PastEndDate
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
		
		print @PYearStartDate
		print @PYearEndDate
		print @StartDate
		print @EndDate
		print @PastStartDate
		print @PastEndDate
			 
			--select * from #DateRange
			--REQUIREMENT COUNT
			INSERT INTO #ReqCount
			SELECT 	
				MAX(CONVERT(DATE,RM.CreatedDate))
				,COUNT(RM.RequirementID)
				,SUM(ISNULL(RM.PositionsOpened,1))
			FROM RequirementMaster RM
				INNER JOIN #TempClientAccountRequirmentForGraph CAR ON CAR.RequirementID = RM.RequirementID
			WHERE (RM.CreatedDate >= @PYearStartDate
				AND RM.CreatedDate <= @PYearEndDate
				OR RM.CreatedDate >= @StartDate
				AND RM.CreatedDate <= @EndDate
				OR (@IsPreviousCompare=1 AND  RM.CreatedDate >= @PastStartDate AND  RM.CreatedDate <= @PastEndDate))
			GROUP BY CAST(RM.CreatedDate  as DATE)

			--SUBMISSION COUNT
			INSERT INTO #SubCount
			SELECT 
				MAX(vws.ActionTakenDate)
				,COUNT(vws.MultipleSelectionID)
			FROM [dbo].[VW_Submission] vws
				INNER JOIN #TempClientAccountRequirmentForGraph CAR WITH(NOLOCK) ON CAR.RequirementID = vws.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vws.ActionTakenByUserID
			WHERE vws.SubmissionStatus = 2
				AND (vws.ActionTakenDate >= CAST(@PYearStartDate AS DATE)
						AND vws.ActionTakenDate <= CAST(@PYearEndDate AS DATE)
						OR vws.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vws.ActionTakenDate <= CAST(@EndDate AS DATE)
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
				INNER JOIN #TempClientAccountRequirmentForGraph CAR WITH(NOLOCK) ON CAR.RequirementID = vwin.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwin.ActionTakenByUserID
			WHERE (vwin.ActionTakenDate >= CAST(@PYearStartDate AS DATE)
						AND vwin.ActionTakenDate <= CAST(@PYearEndDate AS DATE)
						OR vwin.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vwin.ActionTakenDate <= CAST(@EndDate AS DATE)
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
				INNER JOIN #TempClientAccountRequirmentForGraph CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
				INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwh.ActionTakenByUserID
			WHERE (vwh.ActionTakenDate >= CAST(@PYearStartDate AS DATE)
						AND vwh.ActionTakenDate <= CAST(@PYearEndDate AS DATE)
						OR vwh.ActionTakenDate >= CAST(@StartDate AS DATE)
						AND vwh.ActionTakenDate <= CAST(@EndDate AS DATE)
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
				Counts = (
						SELECT COUNT(1)
						FROM [dbo].[VW_Hired] vwh
							INNER JOIN #TempClientAccountRequirmentForGraph CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
							INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID = vwh.ActionTakenByUserID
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
			FROM #DateRange T;

			IF @Type=1
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --IsPreviousCompare=1 AND  
								CONVERT(VARCHAR(12), DateColumn, 107) between @PYearStartDate
									AND @PYearEndDate
								AND  DATEPART(YEAR,DateColumn)=DATEPART(year,@PYearEndDate)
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
			ELSE IF @Type=2
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --IsPreviousCompare=1 AND  
								CONVERT(VARCHAR(12), DateColumn, 107) between @PYearStartDate
									AND @PYearEndDate
								AND  DATEPART(YEAR,DateColumn)=DATEPART(year,@PYearEndDate)
								THEN 
									1
								WHEN  CONVERT(VARCHAR(12), DateColumn, 107) between @PastStartDate AND @PastEndDate								
									AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PastEndDate)
								THEN 
									2
								ELSE 
									3
							END
						,LabelTitle =CASE WHEN Months>=DATEPART(MONTH,@PYearStartDate) AND Months<=DATEPART(MONTH,@PYearEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PYearStartDate) 									   
							THEN 
								@PreviousYearQuarterLabel
							WHEN Months>=DATEPART(MONTH,@PastStartDate) AND Months<=DATEPART(MONTH,@PastEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PastStartDate) 									 
							THEN 
								@PastQuarterLabel
							ELSE
								@CurrentQuarterLabel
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
			ELSE IF @Type=3
				BEGIN
					SELECT DATEPART(MONTH,Min(DateColumn)) as Monthss
					,IsPreviousCompare=CASE WHEN --@IsPreviousCompare=1 AND  
							DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PYearStartDate) 
								AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PYearEndDate)
								AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PYearEndDate)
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
			ELSE IF @Type=5 or @Type=4
				BEGIN
					

					SELECT 
						IsPreviousCompare=CASE WHEN --@IsPreviousCompare=1 AND  
								DATEPART(MONTH,Min(DateColumn))>=DATEPART(MONTH,@PYearStartDate) 
								AND DATEPART(YEAR,Min(DateColumn))=DATEPART(YEAR,@PYearStartDate) 
								AND  DATEPART(MONTH,Min(DateColumn))<=DATEPART(MONTH,@PYearEndDate)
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

						,LabelTitle=CASE WHEN Months>=DATEPART(MONTH,@PYearStartDate) AND Months<=DATEPART(MONTH,@PYearEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PYearStartDate) 									   
							THEN 
								@PreviousYearQuarterLabel
							WHEN Months>=DATEPART(MONTH,@PastStartDate) AND Months<=DATEPART(MONTH,@PastEndDate) AND DATEPART(YEAR,DateColumn)=DATEPART(YEAR,@PastStartDate) 									 
							THEN 
								@PastQuarterLabel
							ELSE
								@CurrentQuarterLabel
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


	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


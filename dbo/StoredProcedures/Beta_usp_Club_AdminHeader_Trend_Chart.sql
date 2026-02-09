



CREATE PROCEDURE [Beta_usp_Club_AdminHeader_Trend_Chart]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03/04/2020
-- Description	: Procedure shows weekly trend for number of requirement log versus
--			      submission,interview,hire for the based on date.
--Parameters	: Exec [Beta_usp_Club_AdminHeader_Trend_Chart]  1,2,'03/28/2021','04/03/2021',0,1081,0,0,'""',0 	
--DECLARE 	   
-- =============================================
@CompanyID INT  = 0
,@Type INT = 0 -------- 1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@ClientAccountTypeID INT=0
,@LogInUserID INT=0
,@ClubID INT=0
,@ClientIDs VARCHAR(2000)= NULL--Nehal
,@UserIDs VARCHAR(2000)=NULL
,@RoleID INT=0
,@IsPreviousCompare BIT=0
AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;
	   
	 --  SET @Type=4
	 --  SET @StartDate='04/01/2017'
		--SET @EndDate='06/30/2017'

	    DECLARE @year int;
		DECLARE @week int;
		DECLARE @PYearStartDate datetime,@PYearEndDate datetime;

		DECLARE @PastQuarterLabel VARCHAR(15)
		DECLARE @CurrentQuarterLabel VARCHAR(15)
		DECLARE @PreviousYearQuarterLabel VARCHAR(15)
																						
		DECLARE @PastStartDate datetime,@PastEndDate datetime;
		

		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID




		--======User Selection=======---
		DECLARE @UserTemp TABLE (UserID INT );
		IF @UserIDs IS NOT NULL AND @UserIDs <> '' AND @UserIDs <> '""'
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT Data FROM DBO.Split(@UserIDs, ',')							  
            END;
		ELSE IF @RoleID>0
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE RoleID=@RoleID
			END
		ELSE 
			BEGIN
				INSERT INTO @UserTemp(UserID)
                SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		--======User Selection=======---

		IF @ClubID=0
			BEGIN
				SET @ClubID=NULL
			END
		--Start Nehal
		IF @ClientIDs = '' OR @ClientIDs = '""'
			BEGIN
				SET @ClientIDs = null;
			END
		DECLARE @IsClient INT=0
        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
		--End
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END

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
		
		

			IF Object_id('tempdb..#ClientAccountRequirment') IS NOT NULL
			BEGIN
				DROP TABLE #ClientAccountRequirment
			END

			 -- get requirement ats by client account
			CREATE Table #ClientAccountRequirment(RequirementID int)

			 INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
						Inner join CategoryMaster CM WITH(NOLOCK) ON CM.CategoryID=RM.CategoryID
					WHERE RM.CompanyID=@CompanyID
						AND CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
					AND CM.ClubID=ISNULL(@ClubID,CM.ClubID)
					AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID IN (SELECT data FROM DBO.Split(@ClientIDs, ',')))
						)--Nehal
					--AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate		
					AND  ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID)))
					AND (RM.RequirementID IN (
								(
								SELECT RequirementID FROM RequirementAssignTxn a WITH(NOLOCK) 
								INNER JOIN @UserTemp amuser ON amuser.UserID= a.UserID
									 WHERE a.RequirementID = RM.RequirementID  AND a.IsRequirementAssignedActive=1)
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a  WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.TeamLead
									WHERE a.RequirementID = RM.RequirementID 
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.AccountManager
									WHERE a.RequirementID = RM.RequirementID 
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.SDMID
									WHERE a.RequirementID = RM.RequirementID
								UNION 
									SELECT RequirementID FROM RequirementUserTxn a WITH(NOLOCK)
										INNER JOIN @UserTemp amuser ON amuser.UserID=a.DSDID
									WHERE a.RequirementID = RM.RequirementID
									)
								)


		CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]
				ON #ClientAccountRequirment ([RequirementID])		


			INSERT INTO #ReqCount
			SELECT 	MAX(CONVERT(DATE,RM.CreatedDate)),
					COUNT(rm.RequirementID)
					,sum(isnull(rm.PositionsOpened,1))
							FROM RequirementMaster RM WITH(NOLOCK)
							INNER JOIN #ClientAccountRequirment CM WITH(NOLOCK)
								ON CM.RequirementID=RM.RequirementID
							WHERE (RM.CreatedDate>=@PYearStartDate
								AND RM.CreatedDate<=@PYearEndDate
								   OR RM.CreatedDate >=@StartDate
								   AND RM.CreatedDate<=@EndDate
								  OR (@IsPreviousCompare=1 AND  RM.CreatedDate>=@PastStartDate
									AND  RM.CreatedDate<=@PastEndDate)	
								   )							
							GROUP  BY cast(RM.CreatedDate  as DATE)
						
		
			--SUBMISSION COUNT
			INSERT INTO #SubCount
			SELECT  MAX(CONVERT(DATE,MS.ActionTakenDate)),
					COUNT(ms.MultipleSelectionID)
			FROM MultipleSelection AS MS WITH (NOLOCK)
			INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
				ON SS.SelectionID = MS.SelectionID
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
				ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
				ON SM.SubmissionID = ST.SubmissionID
			INNER JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID=Ms.UserID
			INNER JOIN Selection S WITH (NOLOCK) 
				ON S.SelectionID = MS.SelectionID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
				ON RM.RequirementID=S.SelectionID
			INNER JOIN #ClientAccountRequirment CAR 
				ON CAR.RequirementID=RM.RequirementID							
			WHERE Ms.CompanyID=@CompanyID			
				AND MS.ActionTaken = 3
				AND SM.SubmissionStatus = 2
				AND SS.ActionID >= 3
				AND (MS.ActionTakenDate>=@PYearStartDate
						AND MS.ActionTakenDate<=@PYearEndDate
					OR MS.ActionTakenDate >=@StartDate
						AND MS.ActionTakenDate<=@EndDate

					 OR (@IsPreviousCompare=1 AND  MS.ActionTakenDate>=@PastStartDate
									AND  MS.ActionTakenDate<=@PastEndDate)	)
				
			GROUP  BY cast(MS.ActionTakenDate as DATE)		
		
			--INTERVIEW COUNT
			INSERT INTO #InterviewCount
			SELECT  MAX(CONVERT(DATE,MS.ActionTakenDate)),
					COUNT(ms.MultipleSelectionID)
			FROM MultipleSelection MS WITH (NOLOCK) 
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID=MS.SelectionID
			INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID=Ms.SelectionID
			INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID
			INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK) ON IRM.InterviewResultID= IM.InterviewResultID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID=CM.CandidateID
			INNER JOIN RequirementMaster RM  WITH (NOLOCK) ON S.RequirementID=RM.RequirementID	
			INNER JOIN #ClientAccountRequirment CAR 
				ON CAR.RequirementID=RM.RequirementID							
			INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID				
			WHERE MS.CompanyID=@CompanyID				
				AND (MS.ActionTaken>= 5)
				AND (MS.ActionTaken NOT IN (8,9,10))
				AND (MS.ActionTakenDate>=@PYearStartDate
				AND MS.ActionTakenDate<=@PYearEndDate
					OR MS.ActionTakenDate >=@StartDate
				AND MS.ActionTakenDate<=@EndDate
				  OR (@IsPreviousCompare=1 AND  MS.ActionTakenDate>=@PastStartDate
									AND  MS.ActionTakenDate<=@PastEndDate)	
				)				
			GROUP  BY cast(MS.ActionTakenDate as DATE)			
		
		
			--HIRED COUNT
			INSERT INTO #HiredCount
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
			INNER JOIN #ClientAccountRequirment CAR 
				ON CAR.RequirementID=RM.RequirementID							
			WHERE MS.CompanyID=@CompanyID				
				AND (ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate)>=@PYearStartDate
				AND ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate)<=@PYearEndDate
				
				OR  ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) >=@StartDate
				AND ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate)<=@EndDate

				OR (@IsPreviousCompare=1 AND  ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate)>=@PastStartDate
									AND  ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate)<=@PastEndDate)	
				)
				AND OAM.HiringStatusID = 2
				AND SS.ActionID =  7 								
				AND Ms.ActionTaken = 7		 						
			GROUP  BY CAST(ISNULL( E.EmploymentStartDate,oam.OfferAcceptedStartDate) AS DATE)
			

			

			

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
			   SELECT CONVERT(DATE,T.DateColumn),
					  WeekNumber,
					  DayNumber,
					  Counts =
			   (
           SELECT count(1) 
           FROM Selection S WITH (NOLOCK)
                INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
               INNER JOIN #ClientAccountRequirment CAR 
				ON CAR.RequirementID=RM.RequirementID							
			    LEFT OUTER JOIN
           (
               SELECT EmploymentOATXNID,
                      EmploymentExpectedEndDate AS EEDate,
                      ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
               FROM EmploymentEnd
           ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                        AND enddate.destrank = 1
           WHERE SS.CompanyID = @CompanyID
                 AND SS.ActionID = 7
                 AND MS.ActionTaken = 7                 
                 AND (HSM.HiringStatusID = 2)                    
            AND CONVERT( VARCHAR(6), E.EmploymentStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, T.DateColumn), 12) 
				AND CONVERT( VARCHAR(6), EEDate, 12) > CONVERT(VARCHAR(6),convert(date,T.DateColumn),12)	 				
       )
       FROM #DateRange T;				  
			 
			 

			IF @Type=1
				BEGIN
					SELECT 
						IsPreviousCompare=CASE WHEN --IsPreviousCompare=1 AND  
							--DATEPART(day,Min(DateColumn))>=DATEPART(day,@PYearStartDate) 
							--	AND  DATEPART(day,Min(DateColumn))<=DATEPART(day,@PYearEndDate)
							--	AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PYearStartDate)
							--	AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PYearEndDate)
								CONVERT(VARCHAR(12), DateColumn, 107) between @PYearStartDate AND @PYearEndDate
								AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PYearEndDate)
								THEN 
									1
								WHEN 
									--DATEPART(day,Min(DateColumn))>=DATEPART(day,@PastStartDate) 
									--AND  DATEPART(day,Min(DateColumn))<=DATEPART(day,@PastEndDate)
									--AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PastStartDate)
									--AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PastEndDate)
									CONVERT(VARCHAR(12), DateColumn, 107) between @PastStartDate AND @PastEndDate									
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
								--DATEPART(day,Min(DateColumn))>=DATEPART(day,@PYearStartDate) 
								--AND  DATEPART(day,Min(DateColumn))<=DATEPART(day,@PYearEndDate)
								--AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PYearStartDate)
								--AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PYearEndDate)
								--AND  DATEPART(YEAR,DateColumn)=DATEPART(year,@PYearEndDate)
								CONVERT(VARCHAR(12), DateColumn, 107) between @PYearStartDate AND @PYearEndDate
								AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PYearEndDate)
								THEN 
									1
								WHEN
								CONVERT(VARCHAR(12), DateColumn, 107) between @PastStartDate AND @PastEndDate
								AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PastEndDate) 
								--	DATEPART(day,Min(DateColumn))>=DATEPART(day,@PastStartDate) 
								--	AND  DATEPART(day,Min(DateColumn))<=DATEPART(day,@PastEndDate)
								--	AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PastEndDate)
								--	AND  DATEPART(Month,Min(DateColumn))<=DATEPART(day,@PastEndDate)
								--	AND DATEPART(YEAR,DateColumn)=DATEPART(year,@PastEndDate)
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

			DROP TABLE #ClientAccountRequirment
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO



CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Trend_Chart_HireProgression]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	04/04/2022
-- Description:	Hire progression by time line
/*
	EXEC Usp_SC_AdminHeader_Trend_Chart_HireProgression
		@StartDate= '11/01/2019',
		@EndDate = '10/30/2020',
		@LocationID =NULL,
		@CompanyID = 1,
		@ClientID = 5
	*/
	/*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
-- =============================================
@StartDate VARCHAR(12)= NULL,
@EndDate VARCHAR(20)= NULL,
@ClientID INT= 0,
@LocationID VARCHAR(2000)=NULL,
@CompanyID INT= 1

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

             DECLARE @PYearStartDate DATETIME
			 DECLARE @PYearEndDate DATETIME
			 DECLARE @Type INT= 5

			IF(@StartDate IS NULL)
				BEGIN
					SET @StartDate=DATEADD(YEAR, -1, GETDATE());
				END

			IF(@EndDate IS NULL)
				BEGIN
					SET @EndDate=GETDATE()
				END

			SET @EndDate=EOMONTH(getdate())

			SET @StartDate=dateadd(day,1, dateadd(year,-1,@EndDate))

			SET @StartDate=DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) 
			SET @EndDate=DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1)


			SET @PYearStartDate=dateadd (YEAR, -1, @StartDate)
			SET @PYearEndDate=dateadd (YEAR, -1, @EndDate)
            --select  @StartDate as StartDate,@EndDate as EndDate,@PYearEndDate as PYearEndDate,@PYearEndDate as PYearEndDate

			DECLARE @tmpLocation TABLE(LocationID INT);

			IF @CompanyID = 0
               OR @CompanyID IS NULL
                BEGIN
                    SET @CompanyID = 1;
                END;
				 
			IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )
                BEGIN
                    INSERT INTO @tmpLocation(LocationID)
                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a
					INNER JOIN statemaster sm WITH(NOLOCK)
						ON sm.statename=a.data
                END
            ELSE
                BEGIN
                    INSERT INTO @tmpLocation(LocationID)
					SELECT StateID FROM StateMAster WITH (NOLOCK)
                END

           
			IF OBJECT_ID(N'tempdb..#DateRange') IS NOT NULL
				BEGIN
					DROP TABLE #DateRange;
				END;
			IF OBJECT_ID(N'tempdb..#HiredCount') IS NOT NULL
				BEGIN
				    DROP TABLE #HiredCount;
				END;
                     
            CREATE TABLE #DateRange
				(DateColumn DATE,
				 DayNumber  INT,
				 WeekNumber INT,
				 Months     INT,
				 Years      INT
				);
			CREATE TABLE #HiredCount
				(ActionDate DATE,
				 Cnt        INT
				);
                     
			WITH DateRange
                  AS (
                  SELECT dt = DATEADD(dd, 0, @startDate)
                  WHERE CASE
                            WHEN @Type = 1
                            THEN DATEADD(dd, 0, @startDate)
                            ELSE DATEADD(dd, 1, @startDate)
                        END <= @endDate
                  UNION ALL
                  SELECT DATEADD(dd, 1, dt)
                  FROM dateRange
                  WHERE DATEADD(dd, 1, dt) <= @endDate),
                  PreviousYearRange
                  AS (
                  SELECT dt = DATEADD(dd, 0, @PYearStartDate)
                  WHERE CASE
                            WHEN @Type = 1
                            THEN DATEADD(dd, 0, @PYearStartDate)
                            ELSE DATEADD(dd, 1, @PYearStartDate)
                        END <= @PYearEndDate
                  UNION ALL
                  SELECT DATEADD(dd, 1, dt)
                  FROM PreviousYearRange
                  WHERE DATEADD(dd, 1, dt) <= @PYearEndDate-- case when @PYearEndDate>GETDATE() then getdate()else @PYearEndDate end
			 
                  )
                  INSERT INTO #DateRange
                         SELECT dt,
                                DATEPART(DAY, Dt) AS DayNumber,
                                DATEPART(wk, Dt) AS WeekNumber,
                                DATEPART(MONTH, dt) AS Months,
                                DATEPART(YEAR, dt)
                         FROM DateRange
                         UNION
                         SELECT dt,
                                DATEPART(DAY, Dt) AS DayNumber,
                                DATEPART(wk, Dt) AS WeekNumber,
                                DATEPART(MONTH, dt) AS Months,
                                DATEPART(YEAR, dt)
                         FROM PreviousYearRange
                         OPTION(MAXRECURSION 0);

			--Hired Count
            INSERT INTO #HiredCount
            SELECT MAX(CONVERT( DATE, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)))
				,COUNT(ms.MultipleSelectionID)                
            FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN vw_RequirementLocation rl WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID
				--LEFT OUTER JOIN AddressMASter am WITH (NOLOCK) ON rl.AddressID = am.AddressID
				--LEFT OUTER JOIN ZIPCodeMASter zcm WITH (NOLOCK) ON am.ZIPCodeID = zcm.ZIPCodeID
				--LEFT OUTER JOIN CityMASter c WITH (NOLOCK) ON zcm.CityID = c.CityID
				--LEFT OUTER JOIN StateMASter sm WITH (NOLOCK) ON c.StateID = sm.StateID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				INNER JOIN @tmpLocation tt ON tt.LocationID = rl.StateID
			WHERE (ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @PYearStartDate AND @PYearEndDate
                          OR ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate)


				AND OAM.HiringStatusID = 2
				AND SS.ActionID = 7
				AND Ms.ActionTaken = 7
				AND RM.ClientID = @ClientID
				AND RST.StatusID <> 10                                 
            GROUP BY CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)
			
			 
            SELECT Months AS Axis
				,Title=CONCAT(LEFT(DATENAME(MONTH, DateColumn), 3),'-',DATEPART(YEAR, DateColumn))
				,Label = LEFT(DATENAME(MONTH, DateColumn), 3)
                ,Years = DATEPART(YEAR, DateColumn)
                ,HiredCount = SUM(ISNULL(hc.cnt, 0))
				,ActiveHeadCount =[dbo].[Udf_GetActiveHeadCountByDateRange](5, Concat(CAST(DATEPART(YEAR, dt.DateColumn) as VARCHAR(4)),'-',CAST(Months   as VARCHAR(4)),'-01') , @ClientID)
				,IsPrevious=CASE WHEN DATEPART(Year,@PYearStartDate)=DATEPART(YEAR, DateColumn) THEN 1 
					WHEN DATEPART(Year,@PYearEndDate)=DATEPART(YEAR, DateColumn) AND DATEPART(Month,@PYearEndDate)>=DATEPART(Month, DateColumn) THEN 1
					ELSE
						0
					 END
			FROM #DateRange dt
				LEFT JOIN #HiredCount hc ON hc.ActionDate = dt.DateColumn
			GROUP BY Months,
				LEFT(DATENAME(MONTH, DateColumn), 3),
                DATEPART(YEAR, DateColumn)
				,DATEPART(Month, DateColumn)
			ORDER BY Years,
				Axis ASC;
             
             
            DROP TABLE #DateRange;
			DROP TABLE #HiredCount;
             
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO


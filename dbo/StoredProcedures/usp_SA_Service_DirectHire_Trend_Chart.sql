

 CREATE PROCEDURE [dbo].[usp_SA_Service_DirectHire_Trend_Chart]
-- =============================================
-- Author		: Brijesh Dixit
-- Create date	: 10-Apr-2025
-- Description	: graph url for Direct Hires..../Replicated from SA
-- Parameters	: Exec [usp_SA_Service_DirectHire_Trend_Chart] '03/07/2021','03/14/2021'	
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate      UpdatedBy         Description
1.         14-Sep-2023		Ravisha           CAB 9795- changed to weekly data for past 2 months instead of last 7 days		   
2.         25-Sep-2023		Ravisha           CAB 9795- As per Tracey's Email	
3.		   23-04-2024        Brajesh			Added the New Chart as old chart has been deprecated By Google(chart.apis.google.com)  			   
	-- =============================================
*/	
--DECLARE	
@StartDate     DATETIME     = NULL
,@EndDate       DATETIME     = NULL

AS
BEGIN
	BEGIN TRY
	   SET NOCOUNT ON;
	   
	   SET  @StartDate  =  DATEADD(day, -60, GETDATE());--DATEADD(WEEK, DATEDIFF(WEEK, 0, getdate()) - 1, 0);
		SET	@EndDate  = GETDATE();--DATEADD(DAY, 6, @StartDateDH);

	   DECLARE @ChartSeries varchar(max) = '';
		DECLARE @ChartColors varchar(max)= '';
		DECLARE @AxisLabels varchar(max)= '';
		DECLARE @ChartLegend varchar(max)= '';
		DECLARE @DataValueMarkers varchar(max)= '';
		DECLARE @Title varchar(max)= '';		
		SET @Title='Number of Direct Hired By Week Trend';
		
		
		
		DECLARE  @TestTableDirectHired TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,
			  Axis			   INT,
			  Label			   varchar(50),
              WeekNum          INT,
              ActualWeekNumber INT,
              DirectHireCount  INT
             );
		DECLARE  @TestTableDirectHiredPrev TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,			 
              WeekNum          INT,
              ActualWeekNumber INT,
			  DirectHiredCountPrev INT
             );
		DECLARE  @TestTableDirectHiredFinal TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,			 
              WeekNum          INT,
              ActualWeekNumber INT,
			  DirectHireCount	INT,
			  DirectHiredCountPrev INT,
			  Axis			   INT,
			  Label			   varchar(50)
             );
		DECLARE @tblWeekNumberChart TABLE (
						StartDate DATE,
						EndDate DATE,
						WeekNum INT,
						ActualWeekNumber INT
					);

		DECLARE @tblWeekNumberChartPrev TABLE
             (StartDate        DATETIME,
              EndDate          DATETIME,
              WeekNum          INT,
              ActualWeekNumber INT
             );

	IF(DATEDIFF(dd,@StartDate,@EndDate) = 0)
		BEGIN
			SET @StartDate = DATEADD(day,-1,@StartDate)
		END

		--Dates for current year
        INSERT INTO @tblWeekNumberChart
            SELECT DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @StartDate)), -1) AS StartDate,
                    DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @StartDate)), 5) AS EndDate,
                    (number + 1) AS WeekNum,
                    DATEPART(week, DATEADD(week, DATEDIFF(week, 1, DATEADD(WK, number, @StartDate)), -1)) AS ActualWeekNumber
            FROM
            (
                SELECT DISTINCT
                        number
                FROM master.dbo.spt_values
                WHERE name IS NULL
            ) n
            WHERE DATEADD(wk, number, @StartDate) <= @EndDate;
		--select * from @tblWeekNumberChart

		--Dates for Previous year
		
   INSERT INTO @tblWeekNumberChartPrev
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber
          )
                    SELECT StartDate = DATEADD(YEAR, -1, StartDate),
                           EndDate = DATEADD(YEAR, -1, EndDate),
                           WeekNum,
                           ActualWeekNumber
                    FROM @tblWeekNumberChart;

		 INSERT INTO @TestTableDirectHired
             (StartDate,
              EndDate,
			  Axis,
			  Label,
              WeekNum,
              ActualWeekNumber,
              DirectHireCount
             )
                    SELECT StartDate,
                           EndDate,
						   CAST(T.ActualWeekNumber AS INT),
						    (SUBSTRING(CONVERT(    VARCHAR(15), T.StartDate, 101), 1, 5)+'-'+SUBSTRING(CONVERT(VARCHAR(15), T.EndDate, 101), 1, 5)),
                           WeekNum,
                           ActualWeekNumber,
                           DirectHireCount =ISNULL(
                    (
                        SELECT COUNT(ISNULL(MS.MultipleSelectionID,0))
							FROM Selection S WITH (NOLOCK)
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
										INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
										INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
										INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
										INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
										INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
										INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
										INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
										LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
											
										LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
										LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
										LEFT OUTER JOIN
									(
										SELECT EmploymentOATXNID,
											EmploymentExpectedEndDate AS EEDate,
											ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
										FROM EmploymentEnd
									) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
						AND enddate.destrank = 1
						LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
									WHERE S.companyid = 14 and SS.ActionID = 7
										AND MS.ActionTaken = 7
										AND OAM.HiringStatusID = 2    
										AND EPSD.EmploymentProjectStatusMasterID IN(11)        
										and RM.ClientID <> 110               
											AND RST.StatusID <> 7
											AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN T.StartDate AND T.EndDate
											--GROUP BY CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)  AS DATE)
						),0)
						FROM @tblWeekNumberChart T;
	--Get data for previous year
				--select * from @TestTableDirectHired
	  INSERT INTO @TestTableDirectHiredPrev
             (StartDate,
              EndDate,
			  WeekNum,
              ActualWeekNumber,
              DirectHiredCountPrev
             )
                    SELECT StartDate,
                           EndDate,
						   WeekNum,
                           ActualWeekNumber,
                           DirectHireCountPrev =ISNULL(
                    (
                        --SELECT top 1 ISNULL(COUNT(S.SelectionID ),0)
						SELECT COUNT(ISNULL(MS.MultipleSelectionID,0))
							FROM Selection S WITH (NOLOCK)
										INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
										INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
										INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
										INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
										INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
										INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
										INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
										INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
										INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
										LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
										LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
										LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
										LEFT OUTER JOIN
									(
										SELECT EmploymentOATXNID,
											EmploymentExpectedEndDate AS EEDate,
											ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
										FROM EmploymentEnd
									) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
						AND enddate.destrank = 1
						LEFT JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
									WHERE S.companyid = 14 and SS.ActionID = 7
										AND MS.ActionTaken = 7
										AND OAM.HiringStatusID = 2    
										AND EPSD.EmploymentProjectStatusMasterID IN(11)
         
										and RM.ClientID <> 110               
											AND RST.StatusID <> 7
											AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN T.StartDate AND T.EndDate
											--GROUP BY CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)  AS DATE)
						),0)
						FROM @tblWeekNumberChartPrev T;


		INSERT INTO @TestTableDirectHiredFinal
             (StartDate,
              EndDate,
              WeekNum,
              ActualWeekNumber,
              DirectHireCount,
			  DirectHiredCountPrev,
			  Axis,
			  Label
             )
                    SELECT TDH.StartDate,
                           TDH.EndDate,
                           TDH.WeekNum,
                           TDH.ActualWeekNumber,
                           TDH.DirectHireCount,
                           TDHP.DirectHiredCountPrev,
						   TDH.Axis,
						   TDH.Label
                    FROM @TestTableDirectHired TDH
                         INNER JOIN @TestTableDirectHiredPrev TDHP ON TDH.ActualWeekNumber = TDHP.ActualWeekNumber
					Order by TDH.WeekNum;

----------------------Executing Main query---------------------------------	
		IF OBJECT_ID('tempdb..#TestTableChart') IS NOT NULL
                 BEGIN
                     DROP TABLE #TestTableChart;
                 END;
             CREATE TABLE #TestTableChart
             (Axis          INT,
              Label         VARCHAR(50),
              DirectHireCount    NUMERIC,
              DirectHiredCountPrev NUMERIC,
			  WeekNum	  INT
             );
             INSERT INTO #TestTableChart
                    SELECT CAST(tt.ActualWeekNumber AS INT),
                           (SUBSTRING(CONVERT(    VARCHAR(15), tt.StartDate, 101), 1, 5)+'-'+SUBSTRING(CONVERT(VARCHAR(15), tt.EndDate, 101), 1, 5)),
                           ISNULL(tt.DirectHireCount, 0),
                           ISNULL(DirectHiredCountPrev, 0),
					  tt.Weeknum
                    FROM @TestTableDirectHiredFinal tt
                    GROUP BY ActualWeekNumber,
                             StartDate,
                             EndDate,
                             DirectHireCount,
                             DirectHiredCountPrev,
					    tt.Weeknum
                    ORDER BY tt.WeekNum ASC;

					
					
	   	-- Get distinct dates for the X axis
	   	SELECT @AxisLabels = @AxisLabels + Label + '|'
	   	FROM #TestTableChart
	   	GROUP BY Label,WeekNum
	   	ORDER BY WeekNum ASC;
			   		
	   	SELECT
	   		@DataValueMarkers = @DataValueMarkers +'N,000000,'+CAST(ROW_NUMBER() OVER ( ORDER BY axis asc ) -1 AS VARCHAR(10)) +',-1,10|',	   		
	   		@ChartSeries = STUFF((SELECT ',' + CAST(ISNULL(DirectHireCount,0) AS varchar(50)) 
                                              FROM #TestTableChart  Order by WeekNum ASC                                           
                                              FOR XML PATH ('')), 1, 1, '')+'|'+
							STUFF((SELECT ',' + CAST(ISNULL(DirectHiredCountPrev,0) AS varchar(50)) 
                                              FROM #TestTableChart    Order by WeekNum ASC                                         
                                              FOR XML PATH ('')), 1, 1, '')
								 
	   		FROM #TestTableChart f1
             GROUP BY Label,
                      Axis, WeekNum
              Order by WeekNum DESC;
			
			set @ChartLegend='Direct Hired '+ CAST(DATEPART(YEAR,GETDATE()) as varchar)+' | Direct Hired '+ CAST(DATEPART(YEAR,GETDATE())-1 as varchar)+'s ';		
            set @ChartColors='96069B,1bb843'
			
			 IF @ChartSeries IS NOT NULL AND @ChartSeries <> ''
            BEGIN
              -- set @ChartSeries = SUBSTRING(@ChartSeries,1,LEN(@ChartSeries)-1);

               set @ChartSeries = REPLACE(@ChartSeries,',|','|');
            END			
            IF @AxisLabels IS NOT NULL AND @AxisLabels <> ''
            BEGIN
               set @AxisLabels = SUBSTRING(@AxisLabels,1,LEN(@AxisLabels)-1);
            END
            IF @ChartLegend IS NOT NULL AND @ChartLegend <> ''
			BEGIN
				 set @ChartLegend = SUBSTRING(@ChartLegend,1,LEN(@ChartLegend)-1);
			END
            IF @DataValueMarkers IS NOT NULL AND @DataValueMarkers <> ''
            BEGIN
               set @DataValueMarkers = SUBSTRING(@DataValueMarkers,1,LEN(@DataValueMarkers)-1);
            END

		SELECT ChartUrlWeeklyDirectHired = 'https://image-charts.com/chart?cht=lc&chs=750x350&chtt='+@Title+'&chdlp=t&chco='+@ChartColors+'&chd=t:'+@ChartSeries+'&chds=a&chxs=0,444242,12,0,lt&chxt=x,y&chxl=0:|'+@AxisLabels+'&chm='+@DataValueMarkers+'&chdl='+@ChartLegend+'&';

				 IF OBJECT_ID('tempdb..#TestTableChart') IS NOT NULL
                 BEGIN
                     DROP TABLE #TestTableChart;
                 END;
	   END TRY
		BEGIN CATCH
		--EXEC dbo.Usperrorhandling
		END CATCH;
END

GO


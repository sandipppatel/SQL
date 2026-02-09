CREATE PROCEDURE [Usp_Report_AMKPISummary] 

/*
Author		: Haresh Kyada
Updated On	: 08/01/2018
Description	: Generate Account Manager KPI Summary for report.
Parameters	: 
Exec [Usp_Report_AMKPISummary] @AMID   = 3
			  ,@StartDate   = '2019-01-01 00:00:00.000'
			  ,@EndDate   = '2019-03-31 00:00:00.000'
*/

--
--DECLARE
@AMID      INT      = 0,
@Kpitype   INT      = 0,
@StartDate DATETIME = NULL, --'2018-01-01'	   
@EndDate   DATETIME = NULL--'2018-01-31'
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             
DECLARE @PYearStartDate DATETIME= NULL, @PYearEndDate DATETIME= NULL, @CalVal INT= 0, @CurPosition INT= 0, @CurReq INT= 0, @PYHires INT= 0, @PYHeadCnt INT= 0;

 SELECT @CurPosition = SUM(RM.PositionsOpened), @CurReq = COUNT(1)
                 FROM RequirementMaster RM
                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                 WHERE CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                       AND rut.AccountManager = @AMID

	 DECLARE @PreviousAchievedRevenue DECIMAl(18,2)
	 DECLARE @AchievedRevenue DECIMAl(18,2)

	

	IF @Kpitype = 2
		BEGIN
			IF DATEDIFF(day, @StartDate, @EndDate) <= 31
				BEGIN
					SET @PYearStartDate = DATEADD(Month, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                END
            ELSE IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
				BEGIN
					SET @PYearStartDate = DATEADD(QUARTER, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                END
            ELSE
                BEGIN
					SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                    SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
				END
		END;
	ELSE
		BEGIN
			SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
            SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
		END;

	    IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                 BEGIN
                     SET @CalVal = 1;					
                 END;
             ELSE
             IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                 BEGIN
                     SET @CalVal = 3;		
					 			
                 END;
             ELSE
                 BEGIN
                     SET @CalVal = 12;
                 END;

	 SELECT @PreviousAchievedRevenue =MonthlyValue * @CalVal
	 FROM KpiConfigMaster WITH(NOLOCK)
	 WHERE AccountManager=@AMID AND [Year]=DATEPART(YEAR,@StartDate)-1 AND KpiLableID=10

	 SELECT @AchievedRevenue =MonthlyValue * @CalVal
	 FROM KpiConfigMaster WITH(NOLOCK)
	 WHERE AccountManager=@AMID AND [Year]=DATEPART(YEAR,@StartDate) AND KpiLableID=10

	 SET @PreviousAchievedRevenue=ISNULL(@PreviousAchievedRevenue,0)
	 SET @AchievedRevenue=ISNULL(@AchievedRevenue,0)

	IF OBJECT_ID('tempdb..#tempCount') IS NOT NULL
		BEGIN
			DROP TABLE #tempCount
		END

		Create TABLE #tempCount (UserID int, Years int,
					Submission int,
					Interview int,
					Hires int,
					[Head Count] int,
					Revenue int
					)

		insert into #tempCount(UserID,Years,Submission,Interview,Hires,[Head Count],Revenue)
		SELECT UserID=@AMID, Years=DATEPART(YEAR,@PYearEndDate), SUM(CASE
                                   WHEN Ms.ActionTaken = 3 
								   AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2
								   AND SS.ActionID NOT IN(8, 9, 10)
                                   THEN 1
                                   ELSE 0
                               END) AS Submission,
                           SUM(CASE WHEN SS.ActionID >= 5 
								AND MS.ActionTaken = 5 
								AND cast( IM.InterviewDateTime AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate
                                THEN 1
                                ELSE 0
                               END) AS Interview,
                           SUM(CASE
                                   WHEN SS.ActionID >= 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 2
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate
                                   THEN 1
                                   ELSE 0
                               END) AS Hires,
                         SUM(CASE
                                   WHEN SS.ActionID = 7
                                        AND Ms.actionTaken = 7
										AND datediff(dd,@PYearEndDate,EmploymentStartDate)<=0 and
											datediff(dd,@PYearStartDate,enddate.EEDate)>=0
											
                                   THEN 1
                                   ELSE 0
                               END) AS [Head Count]

						,Revenue=CASE WHEN @PreviousAchievedRevenue=0 THEN  
						sum(
							 isnull(isnull((DATEDIFF(dd, CASE
                                                              WHEN @PYearStartDate >= E.EmploymentStartDate
                                                              THEN @PYearStartDate
                                                              WHEN @PYearStartDate <= E.EmploymentStartDate  and e.EmploymentStartDate<=@PYearEndDate
                                                              THEN E.EmploymentStartDate
                                                          END, CASE
                                                              WHEN @PYearEndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @PYearEndDate <= EEDate
                                                              THEN @PYearEndDate
                                                          END) + 1)
							  -(DATEDIFF(wk, CASE
                                                              WHEN @PYearStartDate >= E.EmploymentStartDate
                                                              THEN @PYearStartDate
                                                              WHEN @PYearStartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@PYearEndDate
                                                              THEN E.EmploymentStartDate
                                                          END,  CASE
                                                              WHEN @PYearEndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @PYearEndDate <= EEDate
                                                              THEN @PYearEndDate
                                                          END) * 2)
							  -(case datepart(dw, CASE
                                                              WHEN @PYearStartDate >= E.EmploymentStartDate
                                                              THEN @PYearStartDate
                                                              WHEN @PYearStartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@PYearEndDate
                                                              THEN E.EmploymentStartDate
                                                          END) when 1 then 1 else 0 end) 
							  -(case datepart(dw,  CASE
                                                              WHEN @PYearEndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @PYearEndDate <= EEDate
                                                              THEN @PYearEndDate
                                                          END) when 7 then 1 else 0 end),0),0)
							*8*(CASE
							WHEN e.PayRateTypeID = 1
								THEN e.BillRate
							WHEN e.PayRateTypeID = 2
								THEN e.BillRate / 5
							WHEN e.PayRateTypeID = 3
								THEN e.BillRate / 10
							WHEN e.PayRateTypeID = 4
								THEN e.BillRate / 21
							WHEN e.PayRateTypeID = 5
								THEN e.BillRate / (40 * 52)
							WHEN e.PayRateTypeID = 6
								THEN e.BillRate
							END)
							)
						ELSE @PreviousAchievedRevenue END

                    FROM dbo.Selection AS S WITH (NOLOCK)
                        INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = S.RequirementID
						INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID= RM.ClientID
						INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
						INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager

                        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                        LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                        LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                        LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                        LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                        LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
                        LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                        LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                        LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                        LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						LEFT JOIN
                        (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd
                        ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							AND enddate.destrank = 1
                    WHERE ms.ActionTaken>=3 AND 
						((CAST(MS.ActionTakenDate AS DATE) 
							BETWEEN @PYearStartDate AND @PYearEndDate)

							OR (SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) >=@PYearStartDate
										AND CAST(OAM.CreatedDate AS DATE)<=@PYearEndDate
							)

							OR (SS.ActionID >= 5
								AND MS.ActionTaken = 5
								AND SS.ActionID NOT IN(8, 9, 10)
								AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate								
							)
							OR (SS.ActionID = 7
								 AND Ms.actionTaken = 7
								 AND OAM.HiringStatusID = 2
								 AND
								  CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)
								  BETWEEN @PYearStartDate AND @PYearEndDate
							  )
							OR (
								MS.ActionTaken = 7
								AND client.ClientID <> 110
								AND client.ClientAccountTypeID = 1
								AND HSM.HiringStatusID = 2
								AND (CONVERT( VARCHAR(6), EmploymentStartDate, 12) <= 
									CONVERT(VARCHAR(6), CONVERT(DATE, @PYearEndDate), 12)
								AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= 
								CONVERT(VARCHAR(6), CONVERT(DATE, @PYearStartDate), 12)							
							)
						)
					
					)
					AND UM.UserID = @AMID
UNION ALL

	SELECT UserID=@AMID,Years=DATEPART(YEAR,@StartDate), SUM(CASE
                                   WHEN Ms.ActionTaken = 3 
								   AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2
								   AND SS.ActionID NOT IN(8, 9, 10)
                                   THEN 1
                                   ELSE 0
                               END) AS Submission,
                           SUM(CASE WHEN SS.ActionID >= 5 
								AND MS.ActionTaken = 5 
								AND cast( IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate
                                THEN 1
                                ELSE 0
                               END) AS Interview,
                           SUM(CASE
                                   WHEN SS.ActionID >= 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 2
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
                                   THEN 1
                                   ELSE 0
                               END) AS Hires,
							SUM(CASE
                                   WHEN SS.ActionID = 7
                                        AND Ms.actionTaken = 7
										AND datediff(dd,@enddate,EmploymentStartDate)<=0 and
											datediff(dd,@StartDate,enddate.EEDate)>=0
											
                                   THEN 1
                                   ELSE 0
                               END) AS [Head Count]
						,Revenue=CASE WHEN @AchievedRevenue =0 THEN  sum(isnull((DATEDIFF(dd, CASE
                                                              WHEN @StartDate >= E.EmploymentStartDate
                                                              THEN @StartDate
                                                              WHEN @StartDate <= E.EmploymentStartDate  and e.EmploymentStartDate<=@EndDate
                                                              THEN E.EmploymentStartDate
                                                          END, CASE
                                                              WHEN @EndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @EndDate <= EEDate
                                                              THEN @EndDate
                                                          END) + 1)
							  -(DATEDIFF(wk, CASE
                                                              WHEN @StartDate >= E.EmploymentStartDate
                                                              THEN @StartDate
                                                              WHEN @StartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@EndDate
                                                              THEN E.EmploymentStartDate
                                                          END,  CASE
                                                              WHEN @EndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @EndDate <= EEDate
                                                              THEN @EndDate
                                                          END) * 2)
							  -(case datepart(dw, CASE
                                                              WHEN @StartDate >= E.EmploymentStartDate
                                                              THEN @StartDate
                                                              WHEN @StartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@EndDate
                                                              THEN E.EmploymentStartDate
                                                          END) when 1 then 1 else 0 end) 
							  -(case datepart(dw,  CASE
                                                              WHEN @EndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @EndDate <= EEDate
                                                              THEN @EndDate
                                                          END) when 7 then 1 else 0 end),0)
							* 8 *(CASE
								WHEN e.PayRateTypeID = 1
									THEN e.BillRate
								WHEN e.PayRateTypeID = 2
									THEN e.BillRate / 5
								WHEN e.PayRateTypeID = 3
									THEN e.BillRate / 10
								WHEN e.PayRateTypeID = 4
									THEN e.BillRate / 21
								WHEN e.PayRateTypeID = 5
									THEN e.BillRate / (40 * 52)
								WHEN e.PayRateTypeID = 6
									THEN e.BillRate
								END)
							)
							ELSE 
								@AchievedRevenue
							END
                    FROM dbo.Selection AS S WITH (NOLOCK)
                        INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
						INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = S.RequirementID
						INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID= RM.ClientID
						INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
						INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager

                        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                        LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                        LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                        LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                        LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                        LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
                        LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                        LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                        LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                        LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						LEFT JOIN
                        (
							SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd
                        ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							AND enddate.destrank = 1
                    WHERE ms.ActionTaken>=3 AND 
						((CAST(MS.ActionTakenDate AS DATE) 
						BETWEEN @StartDate AND @EndDate)

                          OR (SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) >=@StartDate
										AND CAST(OAM.CreatedDate AS DATE)<=@EndDate
							)


                          OR (SS.ActionID >= 5
								AND MS.ActionTaken = 5
								AND SS.ActionID NOT IN(8, 9, 10)
								AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate								
							)
							OR (SS.ActionID = 7
								 AND Ms.actionTaken = 7
								 AND OAM.HiringStatusID = 2
								 AND
								  CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)
								  BETWEEN @StartDate AND @EndDate
							  )
							OR (
								MS.ActionTaken = 7
								AND client.ClientID <> 110
								AND client.ClientAccountTypeID = 1
								AND HSM.HiringStatusID = 2
								AND (CONVERT( VARCHAR(6), EmploymentStartDate, 12) <= 
									CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
								AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= 
								CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12)							
							)
						)
					
					)
					AND UM.UserID = @AMID


	IF OBJECT_ID('tempdb..#tempResult') IS NOT NULL
		BEGIN
			DROP TABLE #tempResult
		END

		Create TABLE #tempResult (UserID int,
					AccountManager varchar(50),
					KpiLableID	int, 
					ActionText varchar(50),
					PreviousYear int DEFAULT (0),
					PreviousYearCount int DEFAULT (0) ,
					CurrentYear	int DEFAULT (0),
					CurrentYearCount int DEFAULT (0),
					CurrentPosition	int DEFAULT (0) ,
					CurrentRequirement int DEFAULT (0),
					PreviousYearHeadCount int DEFAULT (0),
					MonthlyValue decimal(8,2),
					CalculateType int DEFAULT (0)
					)

		insert into #tempResult(UserID ,
					AccountManager,
					KpiLableID, 
					ActionText,
					PreviousYear,
					PreviousYearCount,
					CurrentYear,
					CurrentYearCount,
					CurrentPosition,
					CurrentRequirement,
					PreviousYearHeadCount,
					MonthlyValue,
					CalculateType
					)
		

     SELECT kcm.UserID,
                    kcm.AccountManager,
					KCM.KpiLableID,
                    kcm.KpiLableText AS ActionText,
                    PreviousYear.Years AS PreviousYear,
                    ISNULL(PreviousYear.ActionCount, 0) AS PreviousYearCount,
                    CurrentYears.Years AS CurrentYear,
                    ISNULL(CurrentYears.ActionCount, 0) AS CurrentYearCount
                    ,CurrentPosition=@CurPosition 
					,CurrentRequirement=@CurReq
					,PreviousYearHeadCount=(select [Head Count] from #tempCount where  Years=DATEPART(year,@PYearEndDate))
					,KCM.MonthlyValue
					,KCM.CalculateType
			FROM(
                 SELECT UM.UserID,
                        um.DisplayUserName AccountManager,
                        klm.KpiLableText,
						Year as Years,
                        CalculateType,
                        CalculationVal,
                        MonthlyValue,
                        klm.KpiLableID
                 FROM KpiConfigMaster KCM WITH (NOLOCK)
                      INNER JOIN KpiLableMaster KLM WITH (NOLOCK) ON klm.KpiLableID = kcm.KpiLableID
                      INNER JOIN PeriodTypeMaster PTM WITH (NOLOCK) ON ptm.PeriodTypeID = kcm.PeriodTypeID
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = kcm.AccountManager
					WHERE UM.UserID = @AMID and KCM.KpiLableID<>10
						AND [YEAR] = YEAR(@StartDate)
					)KCM
				LEFT JOIN (
					SELECT UserID,Years,ActionText,ActionCount
						FROM
						(
						select * from #tempCount where Years=DATEPART(year,@PYearEndDate)
						) p UNPIVOT(ActionCount FOR ActionText IN(Revenue,
							Submission,
							Interview,
							Hires,
							[Head Count])) AS unpvt
				)PreviousYear 
					on PreviousYear.ActionText = KCM.KpiLableText
				
				LEFT JOIN (				
					SELECT UserID,Years,ActionText,ActionCount
						FROM
						(select * from #tempCount where Years=DATEPART(year,@StartDate)
						) CurrentYears UNPIVOT(ActionCount FOR ActionText IN(Revenue,
							Submission,
							Interview,
							Hires,
							[Head Count])) AS unpvt
					)CurrentYears  on CurrentYears.Years=KCM.Years
					AND CurrentYears .ActionText = KCM.KpiLableText

			SELECT  
				t.UserID
				,t.AccountManager
				,t.ActionText
				,t.PreviousYear
				,t.PreviousYearCount
				,t.CurrentYear
				,t.CurrentYearCount
				,ResultInPer=CONVERT(DECIMAL(12,0), CASE WHEN t.KpiLableID = 1
									THEN (t.CurrentYearCount * 100 )/ CASE WHEN t.CalculateType = 0
																		THEN((t.PreviousYearCount * t.MonthlyValue) / 100)
																			ELSE t.MonthlyValue * @CalVal
																		END
								WHEN t.KpiLableID = 2
									THEN (t.CurrentYearCount * 100) / CASE WHEN(t.MonthlyValue * t.CurrentPosition) > 0
																		THEN(t.MonthlyValue * t.CurrentPosition)
																			ELSE 1
																		END
								WHEN t.KpiLableID = 3
								THEN (t.CurrentYearCount * 100) / CASE WHEN(sub.CurrentYearCount *  (kcm.CalculationVal/100)) > 0
																	THEN(sub.CurrentYearCount *  (kcm.CalculationVal/100))
																		ELSE 1
																	END
								WHEN t.KpiLableID = 4
								THEN (t.CurrentYearCount * 100) / CASE	WHEN((t.CurrentPosition *  (kcm.CalculationVal/100)) + (sub.CurrentYearCount * 0.25)) > 0
																		THEN((t.CurrentPosition *  (kcm.CalculationVal/100)) + (sub.CurrentYearCount * 0.25))
																			ELSE 1
																		END
								WHEN t.KpiLableID = 5
								THEN (t.CurrentYearCount * 100) / CASE WHEN (t.PreviousYearHeadCount + (t.PreviousYearHeadCount *  (kcm.CalculationVal/100))) > 0
																		THEN(t.PreviousYearHeadCount + (t.PreviousYearHeadCount *  (kcm.CalculationVal/100)))
																			ELSE 1
																		END
							END,0)
				,PlannedResult= CONVERT(DECIMAL(12,0),CASE
								WHEN t.KpiLableID = 1 THEN 
									CASE WHEN t.CalculateType = 0
										 THEN((t.PreviousYearCount * t.MonthlyValue) / 100)
										 ELSE(t.MonthlyValue * @CalVal)
									 END  

								WHEN t.KpiLableID = 2
								THEN (t.MonthlyValue * t.CurrentPosition)
								WHEN t.KpiLableID = 3
								THEN (sub.CurrentYearCount* (kcm.CalculationVal/100))
								WHEN t.KpiLableID = 4
								THEN (t.CurrentPosition * (kcm.CalculationVal/100)) + (sub.CurrentYearCount * 0.25)
								WHEN t.KpiLableID = 5
								THEN (t.PreviousYearHeadCount + (t.PreviousYearHeadCount * (kcm.CalculationVal/100)))
							END ,0)
				,ActualResult=t.CurrentYearCount-t.PreviousYearCount
				,ActualResultInPer=((100 * t.CurrentYearCount) / (CASE
																 WHEN t.PreviousYearCount= 0
																 THEN 1
																 ELSE t.PreviousYearCount
																 END)) - 100
		
			FROM #tempResult t
			 left join #tempResult sub on sub.KpiLableID=t.KpiLableID-1	
			 inner join KpiConfigMaster kcm on kcm.AccountManager = t.UserID  AND [YEAR] = YEAR(@StartDate) AND kcm.KpiLableID = t.KpiLableID
	
			DROP TABLE #tempCount
			DROP TABLE #tempResult

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO



CREATE PROCEDURE [Beta_usp_Report_AMKPISummary]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 03/11/2020
-- Description	: Get All Account manager KPI
--Parameters	: Exec [Beta_usp_Report_AMKPISummary] 0,1,0,0,2019,1
-- =============================================
	@UserID INT = 0
	,@Kpitype INT = 0
	,@DatePreset INT=1
	,@QuarterOrMonth INT=1
	,@Year INT=0
	,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @InHouseClientID INT=110

		IF(@UserID=0)
			BEGIN
				SET @UserID=NULL
			END
		DECLARE @StartDate DATETIME = NULL
			,@EndDate DATETIME = NULL
			,@PStartDate DATETIME= NULL
			,@PEndDate DATETIME= NULL
			,@CalVal INT= 0
			,@CurPosition INT=0
			,@CurReq INT= 0
			,@PYHires INT= 0
			,@PYHeadCnt INT= 0
			,@PYearStr VARCHAR(20)
			,@CYearStr VARCHAR(20)
		DECLARE @pyear int
			,@PreviousAchievedRevenue DECIMAl(18,2)
			,@AchievedRevenue DECIMAl(18,2)
			,@MonthOrQuarterName VARCHAR(25)
			,@PMonthOrQuarterName VARCHAR(25)
	
		SET @pyear=@year-1

		IF(@DatePreset=0)
			BEGIN
				SET @CalVal = 12;
				SET @StartDate=DATEADD(yy,@year-1900,0)
				SET @EndDate=DATEADD(yy,@year-1899,-1)

				SET @PStartDate=DATEADD(yy,@pyear-1900,0)
				SET @PEndDate=DATEADD(yy,@pyear-1899,-1)
				
				SET @PYearStr=LTRIM(RTRIM(STR(DATEPART(YEAR,@pStartDate))))
				SET @CYearStr=LTRIM(RTRIM(STR(DATEPART(YEAR,@StartDate))))
			END

		ELSE IF(@DatePreset=1)
			BEGIN
				SET @CalVal = 1;
				SET @StartDate=DATEADD(MONTH, @QuarterOrMonth - 1, DATEADD(YEAR, @year - 1900, 0)) 
				SET @EndDate=DATEADD(MONTH, @QuarterOrMonth,DATEADD(YEAR, @year - 1900, -1)) 
				SET @MonthOrQuarterName= DateName(MONTH,DATEADD(MONTH,@QuarterOrMonth,0)-1)

				IF(@Kpitype=2)
					BEGIN
						SET @PStartDate=DATEADD(month,-1,@StartDate)
						SET @PEndDate=DATEADD(month,-1,@EndDate)
					END
				ELSE
					BEGIN
						SET @PStartDate=DATEADD(MONTH, @QuarterOrMonth - 1, DATEADD(YEAR, @pyear - 1900, 0)) 
						SET @PEndDate=DATEADD(MONTH, @QuarterOrMonth,DATEADD(YEAR, @pyear - 1900, -1)) 		
					END 		

				SET @PYearStr= CONCAT(DateName(MONTH,@PStartDate),'-', LTRIM(RTRIM(STR(DATEPART(YEAR,@pStartDate)))))
				SET @CYearStr=CONCAT(DateName(MONTH,@StartDate),'-', LTRIM(RTRIM(STR(DATEPART(YEAR,@StartDate)))))
			END 
		ELSE IF(@DatePreset=2)
			BEGIN
				SET @CalVal = 3;
				SET @StartDate=DATEFROMPARTS(@year,(@QuarterOrMonth * 3)-2,1) 
				SET @EndDate=EOMONTH(DATEFROMPARTS(@year,@QuarterOrMonth * 3,1)) 
		
				SET @PStartDate=DATEFROMPARTS(@pyear,(@QuarterOrMonth * 3)-2,1) 
				SET @PEndDate=EOMONTH(DATEFROMPARTS(@pyear,@QuarterOrMonth * 3,1)) 

				SET @PYearStr=FORMAT(datepart(quarter,@PStartDate),'Q#-')+FORMAT(@PStartDate,'yyyy')
				SET @CYearStr=FORMAT(datepart(quarter,@StartDate),'Q#-')+FORMAT(@StartDate,'yyyy')
			END            


		
		 IF OBJECT_ID('tempdb..#TempCount') IS NOT NULL
			BEGIN
				DROP TABLE #TempCount
			END

		IF OBJECT_ID('tempdb..#TempRequirement') IS NOT NULL
			BEGIN
				DROP TABLE #TempRequirement
			END

		 SELECT RUT.AccountManager,CurrentPosition=SUM(RM.PositionsOpened),CurrentReq=COUNT(1)
		 INTO #TempRequirement
		 FROM RequirementMaster RM
			  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
		 WHERE RM.CompanyID=@CompanyID AND CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND rut.AccountManager = ISNULL(@UserID,RUT.AccountManager)
		 GROUP BY RUT.AccountManager

	 

	
		CREATE TABLE #TempCount(UserID INT,
			Years INT,
			CurrentName VARCHAR(20),
			Submission INT,
			Interview INT,
			Hires INT,
			HeadCount INT,
			Revenue INT
		)


		INSERT INTO #TempCount(UserID,Years,CurrentName,Submission,Interview,Hires,HeadCount,Revenue)
		SELECT um.UserID
			,Years=DATEPART(YEAR,@StartDate)
			,CurrentName='Currents'
			,Submission=SUM(CASE WHEN Ms.ActionTaken = 3  AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2 AND SS.ActionID NOT IN(8, 9, 10) THEN 
					1
				ELSE 
					0 
				END)
			,Interview=SUM(CASE WHEN SS.ActionID >= 5  AND MS.ActionTaken = 5  AND cast( IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
				ELSE
					0
				END)
			,Hires=SUM(CASE WHEN SS.ActionID >= 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 2 AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
				ELSE
					0
				END)
			,HeadCount=SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND datediff(dd,@enddate,EmploymentStartDate)<=0 AND DATEDIFF(dd,@StartDate,enddate.EEDate)>=0 THEN 
					1
				ELSE 
					0
					END) 
			,Revenue=SUM(ISNULL((DATEDIFF(dd, CASE WHEN @StartDate >= E.EmploymentStartDate THEN @StartDate
                       WHEN @StartDate <= E.EmploymentStartDate  and e.EmploymentStartDate<=@EndDate
                       THEN E.EmploymentStartDate
                       END, CASE
							WHEN @EndDate >= EEDate THEN EEDate
							WHEN @EndDate <= EEDate THEN @EndDate
							END) + 1)
						-(DATEDIFF(wk, CASE
							WHEN @StartDate >= E.EmploymentStartDate
								THEN @StartDate
                            WHEN @StartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@EndDate
								THEN E.EmploymentStartDate
                            END,CASE
								WHEN @EndDate >= EEDate
									THEN EEDate
                                WHEN @EndDate <= EEDate
									THEN @EndDate
                                END) * 2)
							  -(CASE DATEPART(dw, CASE
                                                  WHEN @StartDate >= E.EmploymentStartDate
													THEN @StartDate
                                                  WHEN @StartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@EndDate
													THEN E.EmploymentStartDate
                                                    END) WHEN 1 THEN 1 ELSE 0 END) 
							  -(CASE DATEPART(dw,  CASE
									WHEN @EndDate >= EEDate
										THEN EEDate
                                    WHEN @EndDate <= EEDate
										THEN @EndDate
                                    END) WHEN 7 THEN 1 ELSE 0 END),0)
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
			WHERE
				RM.ClientID<>@InHouseClientID
				AND  S.CompanyID=@CompanyID AND ms.ActionTaken>=3 
				AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)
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
					AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate
				)
				OR (MS.ActionTaken = 7
					AND client.ClientID <> 110
					AND client.ClientAccountTypeID = 1
					AND HSM.HiringStatusID = 2
					AND (CONVERT( VARCHAR(6), EmploymentStartDate, 12) <=CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
					AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >=CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12))
				)					
			)
			AND UM.UserID = ISNULL(@UserID,UM.UserID)
			GROUP BY um.UserID
		UNION ALL 
		SELECT um.UserID
			,Years=DATEPART(YEAR,@PStartDate)
			,CurrentName='Previous'
			,Submission=SUM(CASE WHEN Ms.ActionTaken = 3  AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2 AND SS.ActionID NOT IN(8, 9, 10) THEN 
					1
				ELSE 
					0 
				END)
			,Interview=SUM(CASE WHEN SS.ActionID >= 5  AND MS.ActionTaken = 5  AND cast( IM.InterviewDateTime AS DATE) BETWEEN @PStartDate AND @PEndDate THEN 
					1
			    ELSE
					0
			    END)
			,Hires=SUM(CASE WHEN SS.ActionID >= 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 2 AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @PStartDate AND @PEndDate THEN 
					1
			    ELSE
					0
			    END)
			,HeadCount=SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND datediff(dd,@PEndDate,EmploymentStartDate)<=0 AND DATEDIFF(dd,@PStartDate,enddate.EEDate)>=0 THEN 
					1
				ELSE 
					0
			        END) 
			,Revenue=SUM(ISNULL((DATEDIFF(dd, CASE WHEN @PStartDate >= E.EmploymentStartDate THEN @PStartDate
			               WHEN @PStartDate <= E.EmploymentStartDate  and e.EmploymentStartDate<=@PEndDate
			               THEN E.EmploymentStartDate
			               END, CASE
								WHEN @PEndDate >= EEDate THEN EEDate
								WHEN @PEndDate <= EEDate THEN @EndDate
								END) + 1)
							-(DATEDIFF(wk, CASE
								WHEN @PStartDate >= E.EmploymentStartDate
									THEN @PStartDate
			                    WHEN @PStartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@PEndDate
									THEN E.EmploymentStartDate
			                    END,  CASE
									WHEN @PEndDate >= EEDate
										THEN EEDate
			                        WHEN @PEndDate <= EEDate
										THEN @PEndDate
			                        END) * 2)
								  -(CASE DATEPART(dw, CASE
			                                          WHEN @PStartDate >= E.EmploymentStartDate
														THEN @PStartDate
			                                          WHEN @PStartDate <= E.EmploymentStartDate and e.EmploymentStartDate<=@PEndDate
														THEN E.EmploymentStartDate
			                                            END) WHEN 1 THEN 1 ELSE 0 END) 
								  -(CASE DATEPART(dw,  CASE
										WHEN @PEndDate >= EEDate
											THEN EEDate
			                            WHEN @PEndDate <= EEDate
											THEN @EndDate
			                            END) WHEN 7 THEN 1 ELSE 0 END),0)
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
			WHERE RM.ClientID<>@InHouseClientID 
				AND  S.CompanyID=@CompanyID AND ms.ActionTaken>=3 
				AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @PStartDate AND @PEndDate)
				OR (SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 1
					AND CAST(OAM.CreatedDate AS DATE) >=@PStartDate
					AND CAST(OAM.CreatedDate AS DATE)<=@PEndDate
				)
				OR (SS.ActionID >= 5
					AND MS.ActionTaken = 5
					AND SS.ActionID NOT IN(8, 9, 10)
					AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @PStartDate AND @PEndDate
				)
				OR (SS.ActionID = 7
					AND Ms.actionTaken = 7
					AND OAM.HiringStatusID = 2
					AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @PStartDate AND @PEndDate
				)
				OR (MS.ActionTaken = 7
					AND client.ClientID <> 110
					AND client.ClientAccountTypeID = 1
					AND HSM.HiringStatusID = 2
					AND (CONVERT( VARCHAR(6), EmploymentStartDate, 12) <=CONVERT(VARCHAR(6), CONVERT(DATE, @PEndDate), 12)
					AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >=CONVERT(VARCHAR(6), CONVERT(DATE, @PStartDate), 12))
				)					
			)
			AND UM.UserID = ISNULL(@UserID,UM.UserID)
			GROUP BY um.UserID

		
			IF OBJECT_ID('tempdb..#TempFinal') IS NOT NULL
			BEGIN
				DROP TABLE #TempFinal
			END
		
			CREATE TABLE #TempFinal(UserID INT,
				KpiLableID INT,
				Currents DECIMAL(18,2),
				Previous DECIMAL(18,2)		
			)

			INSERT INTO #TempFinal(UserID,KpiLableID,Currents,Previous)		
			Select UserID, CASE WHEN lable = 'Revenue' then 1
			WHEN lable = 'Submission' then 2 
			WHEN lable = 'Interview' then 3 
			WHEN lable = 'Hires' then 4 
			WHEN lable = 'HeadCount' then 5
			WHEN lable = 'CurrentPosition' then -1 
			WHEN lable = 'CurrentReq' then -2 END KpiLableID,Currents,Previous 
			FROM 
			(
			SELECT UserID,CurrentName,Submission,Interview,Hires,HeadCount,Revenue,CurrentPosition=CASE WHEN CurrentPosition=0 THEN 1 ELSE CurrentPosition END,CurrentReq
	   			FROM #TempCount TC
				 LEFT JOIN #TempRequirement TR ON TR.AccountManager=TC.UserID
			  --where TC.UserID=3  
			)t UNPIVOT
			(
			  val FOR lable IN (Submission	,Interview	,Hires	,HeadCount	,Revenue,CurrentPosition,CurrentReq) 
			  ) AS sub 
			  Pivot 
			  (
				 MAX(val) FOR CurrentName IN (Currents, Previous)
			  ) AS INT
			  ORDER BY UserID DESC



			SELECT 		
				UM.UserID
				,um.DisplayUserName
				,KpiType=@Kpitype
				,KCM.KpiLableID
				,klm.KpiLableText
				,PreviousYear=@PYearStr
				,Previous=CASE WHEN  KCM.KpiLableID = 1 THEN ISNULL(PreviousYearTarget.AchiveRevenue,TF.Previous) ELSE  Tf.Previous END			
				,CurrentYear=@CYearStr
				,Currents=CASE WHEN  KCM.KpiLableID = 1 THEN ISNULL(CurrentYearTarget.AchiveRevenue,TF.Currents) ELSE Tf.Currents END			
				,ResultInPer=CONVERT(DECIMAL(18,2), 
					   CASE WHEN KCM.KpiLableID = 1
							THEN ( ISNULL(CurrentYearTarget.AchiveRevenue,TF.Currents)* 100 ) 
								/ CASE WHEN KCM.CalculateType = 0
									THEN((CASE WHEN PreviousYearTarget.AchiveRevenue > 0 THEN PreviousYearTarget.AchiveRevenue ELSE 
									   CASE WHEN tf.Previous > 0 THEN 
									   tf.Previous ELSE 1 END END  * KCM.MonthlyValue) / 100)
									ELSE 
									   CASE WHEN (KCM.MonthlyValue * @CalVal) > 0 THEN (KCM.MonthlyValue * @CalVal) ELSE 1 END
									END
						WHEN KCM.KpiLableID = 2
							THEN (tf.Currents* 100) / CASE WHEN(KCM.MonthlyValue * CurrentPos.Currents) > 0
																		THEN(KCM.MonthlyValue * CurrentPos.Currents)
																			ELSE 1
																		END
						WHEN KCM.KpiLableID = 3
								THEN (tf.Currents * 100) / CASE WHEN(TFP.Currents*  (kcm.CalculationVal/100)) > 0
																	THEN(TFP.Currents *  (kcm.CalculationVal/100))
																		ELSE 1
																	END
						WHEN KCM.KpiLableID = 4
								THEN (tf.Currents * 100) / CASE	WHEN((CurrentPos.Currents *  (kcm.CalculationVal/100)) + (TFP.Currents * 0.25)) > 0
																	THEN((CurrentPos.Currents *  (kcm.CalculationVal/100)) + (TFP.Currents * 0.25))
																		ELSE 1
																	END	
						WHEN KCM.KpiLableID = 5
								THEN (tf.Currents * 100) / CASE WHEN (tf.Previous + (tf.Previous*  (kcm.CalculationVal/100))) > 0
																	THEN(tf.Previous + (tf.Previous * (kcm.CalculationVal/100)))
																		ELSE 1
																	END
						END,0)	
				,PlannedResult= CONVERT(DECIMAL(18,2),CASE
								WHEN KCM.KpiLableID = 1 THEN 
									CASE WHEN KCM.CalculateType = 0
										 THEN((tf.Previous * KCM.MonthlyValue) / 100)
										 ELSE(KCM.MonthlyValue * @CalVal)
									 END  

								WHEN KCM.KpiLableID = 2
								THEN (KCM.MonthlyValue * CurrentPos.Currents)
								WHEN KCM.KpiLableID = 3
								THEN (tfp.Currents* (kcm.CalculationVal/100))
								WHEN KCM.KpiLableID = 4
								THEN (CurrentPos.Currents * (kcm.CalculationVal/100)) + (TFP.Currents * 0.25)
								WHEN KCM.KpiLableID = 5
								THEN (tf.Previous + (tf.Previous* (kcm.CalculationVal/100)))
							END,0) 
				,ActualResult=CONVERT(DECIMAL(18,2),CASE WHEN  KCM.KpiLableID = 1 THEN 
						ISNULL(CurrentYearTarget.AchiveRevenue,TF.Currents)-(ISNULL(PreviousYearTarget.AchiveRevenue,tf.Previous))
					ELSE
						tf.Currents - tf.Previous
					END,0)
				,ActualResultInPer=CONVERT(DECIMAL(18,2),CASE WHEN  KCM.KpiLableID = 1 THEN ((100 * ISNULL(CurrentYearTarget.AchiveRevenue,TF.Currents)) / (CASE
																 WHEN ISNULL(PreviousYearTarget.AchiveRevenue,TF.Previous)= 0
																 THEN 1
																 ELSE ISNULL(PreviousYearTarget.AchiveRevenue,TF.Previous)
																 END)) - 100
									ELSE	
										((100 * tf.Currents) / (CASE
																 WHEN tf.Previous= 0
																 THEN 1
																 ELSE tf.Previous
																 END)) - 100
									END,0)
				FROM KpiConfigMaster KCM WITH (NOLOCK)
				INNER JOIN KpiLableMaster KLM WITH (NOLOCK) ON klm.KpiLableID = kcm.KpiLableID
				INNER JOIN PeriodTypeMaster PTM WITH (NOLOCK) ON ptm.PeriodTypeID = kcm.PeriodTypeID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = kcm.AccountManager
				LEFT JOIN #TempFinal TF ON TF.UserID=UM.UserID AND TF.KpiLableID=KCM.KpiLableID
				LEFT JOIN 
					(SELECT AccountManager,MonthlyValue * @CalVal as AchiveRevenue from KpiConfigMaster 
						WHERE KpiLableID=10 and year=DATEPART(YEAR,@StartDate)
					)AS CurrentYearTarget ON CurrentYearTarget.AccountManager=KCM.AccountManager
				LEFT JOIN 
					(SELECT AccountManager,MonthlyValue * @CalVal as AchiveRevenue from KpiConfigMaster 
						WHERE KpiLableID=10 and year=DATEPART(YEAR,@PStartDate)
					)as PreviousYearTarget ON PreviousYearTarget.AccountManager=KCM.AccountManager			
				LEFT JOIN 
					(SELECT Currents,Previous,KpiLableID,UserID from #TempFinal WHERE KpiLableID =-1
					)AS CurrentPos ON CurrentPos.UserID=KCM.AccountManager
				LEFT JOIN #TempFinal TFP ON TFP.UserID=UM.UserID AND TFP.KpiLableID=KCM.KpiLableID - 1
				WHERE KCM.CompanyID=@CompanyID 
					AND  KCM.KpiLableID<>10
					AND KCM.[YEAR] = @Year
					AND KCM.AccountManager=ISNULL(@UserID,UM.UserID) 
					AND UM.RoleID in (2,33,34)
				
		
				DROP TABLE #TempFinal
				DROP TABLE #TempCount
				DROP TABLE #TempRequirement

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO


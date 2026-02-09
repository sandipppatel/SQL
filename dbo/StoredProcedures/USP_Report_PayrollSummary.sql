CREATE PROCEDURE [USP_Report_PayrollSummary] 
-- =============================================
-- Author		: SHAILESH DESAI
-- Create date	: 22-05-2019
-- Description	: Payroll Summary Report for Finance
-- EXEC USP_Report_PayrollSummary '04/02/2018', '04/30/2018'
-- =============================================
--DECLARE
@StartDate   DATETIME = NULL,---'10/21/2019',
--@EndDate DateTime = 0,
@Type        BIT      = 0,
@PayrollType INT      = 0,
@IsSalaried  BIT      = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @FilterID INT= 0;
             DECLARE @StartWeekno INT= 0;
             DECLARE @EndWeekno INT= 0;
             DECLARE @EndDate DATETIME = NULL;
             DECLARE @WeeklyPayroll BIT= 0;
             SET @StartWeekno = DATEPART(WK, @StartDate);
             IF(@PayrollType = 1)
                 BEGIN
                     SET @EndWeekno = @StartWeekno;
                     SET @EndDate = DATEADD(dd, 6, @StartDate);
                     SET @WeeklyPayroll = 1;
                 END;
             ELSE
                 BEGIN
                     SET @EndWeekno = @StartWeekno + 1;
                     SET @EndDate = DATEADD(dd, 13, @StartDate);
                     SET @WeeklyPayroll = 0;
                 END;

             IF @Type = 1
                 BEGIN
                     SET @FilterID = 2;
                 END;
             ELSE
                 BEGIN
                     SET @FilterID = 0;
                 END;
			IF OBJECT_ID('tempdb..#ClientWeekNo')IS NOT NULL
				BEGIN
						DROP TABLE #ClientWeekNo
				END

			IF OBJECT_ID('tempdb..#tmpBiWeekly')IS NOT NULL
				BEGIN
					DROP TABLE #tmpBiWeekly
				END
			IF OBJECT_ID('tempdb..#tmpWeekly')IS NOT NULL
				BEGIN
					DROP TABLE #tmpWeekly
				END
			
			IF OBJECT_ID('tempdb..#Weekresult')IS NOT NULL
				BEGIN
					DROP TABLE #Weekresult
				END
			IF OBJECT_ID('tempdb..#BiWeekresult')IS NOT NULL
				BEGIN
					DROP TABLE #BiWeekresult
				END

			SELECT dbo.UDF_GetWeeknoByClientDate(FCM.FinanceClientID,@StartDate) Weekno,fcm.FinanceClientID
                  INTO #ClientWeekNo from FinanceClientMaster fcm WITH (NOLOCK)

			IF(@PayrollType = 1)
                 BEGIN
                   SELECT * INTO #tmpWeekly FROM (
                          SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 CASE WHEN EM.IsSalaried = 1 THEN 0 ELSE ISNULL(QBTW.QBTHoursWorked, 0)END AS QBTHoursWorked,
                                 ISNULL(QBTP.QBTPayRollTypeText, NULL) AS QBTPayRollTypeText,
								 QBTP.QBTPayRollTypeID,
                                 FCM.ClientName,
                                 CAST(QBTW.QBTDated AS DATE) QBTDated,
								 QBT.QBTWeekNo
                          FROM QBTimesheet QBT WITH (NOLOCK)
                               LEFT JOIN dbo.QBTimesheetWorkedHours QBTW WITH (NOLOCK) ON QBTW.QBTimesheetID = QBT.QBTimesheetID
                               LEFT JOIN dbo.QBTPayRollTypeMaster QBTP WITH (NOLOCK) ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON em.EmploymentMasterID = QBT.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = QBT.ClientID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
                               INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                               INNER JOIN #ClientWeekNo CWN WITH (NOLOCK) ON CWN.FinanceClientID = FCM.FinanceClientID
                          WHERE QBT.QBTWeekNo = CWN.Weekno
                                --QBT.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno
                                AND QBTW.IsDeleted = 0
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND QBT.QBTYear = DATEPART(YEAR, @StartDate)
                                AND EM.WeeklyPayroll = @WeeklyPayroll
                                AND QBT.ClientID NOT IN(38, 45) -- Remove Abbott India and Kelly FSP Client
                               AND QBTW.FinanceTimeSheetStatusID IN(1, 2, 3, 4, 5, 6, 7, 13, 14, 18)
                          AND (((@IsSalaried > 0)
                                AND (EM.IsSalaried <> @IsSalaried
                                     OR EM.IsSalaried IS NULL))
                               OR ((@IsSalaried = 0)
                                   AND (1 = 1)))

                          UNION ALL

                          SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 0 AS QBTHoursWorked,
                                 '' AS QBTPayRollTypeText,
								 0 as QBTPayRollTypeID,
                                 FCM.ClientName,
                                 NULL QBTDated,
								 0 as QBTWeekNo
                          FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                               LEFT OUTER JOIN
                          (
                              SELECT EmploymentOATXNID,
                                     EmploymentExpectedEndDate AS EEDate,
                                     ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                              FROM EmploymentEnd
                          ) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                       AND enddate.destrank = 1
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               LEFT JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                               INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = MS.SelectionID
                               INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                               INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                               INNER JOIN FinanceSourceProsClientMapping FSCM WITH (NOLOCK) ON FSCM.ClientID = RM.ClientID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
                          WHERE CONVERT(VARCHAR(6), OAM.OfferAcceptedStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
                                AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12)
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND EM.WeeklyPayroll = @WeeklyPayroll
                                AND RM.ClientID NOT IN(230, 233) -- Remove Abbott India and Kelly FSP Client                                                    
                                AND (((@IsSalaried > 0)
                                     AND (EM.IsSalaried <> @IsSalaried
                                          OR EM.IsSalaried IS NULL))
                                    OR ((@IsSalaried = 0)
                                        AND (1 = 1)))) as tmp

                          SELECT QBTPayRollTypeText,EmployeeName,EmployeeId,ClientName,QBTPayRollTypeID,							  
                              CASE WHEN QBTPayRollTypeID=10 THEN SUM(QBTHoursWorked)
									   + ( CASE WHEN (SELECT SUM(QBTHoursWorked) FROM #tmpWeekly WHERE  EmployeeId=cc.EmployeeId AND QBTPayRollTypeID=9 AND QBTWeekNo=cc.QBTWeekNo )> 40 THEN 
									   (SELECT SUM(QBTHoursWorked) from #tmpWeekly WHERE  EmployeeId=cc.EmployeeId AND QBTPayRollTypeID=9 AND QBTWeekNo=cc.QBTWeekNo)-40 ELSE 0 END)
                                  WHEN QBTPayRollTypeID=9 THEN 
										CASE WHEN SUM(QBTHoursWorked)>40
											THEN 40
											ELSE 
												SUM(QBTHoursWorked)
											END
									ELSE
											SUM(QBTHoursWorked)

                                 END AS QBTHoursWorked 
                              
                              INTO #Weekresult FROM #tmpWeekly CC
                              GROUP BY QBTPayRollTypeText,EmployeeName,EmployeeId,ClientName,QBTPayRollTypeID,QBTWeekNo


							  SELECT ClientName,
                                 EmployeeId,
                                 EmployeeName,
                                 ISNULL([Salary], 0) [Salary],
                                 ISNULL([Sick Salary], 0) [Sick Salary],
                                 ISNULL([Vacation Salary], 0) [Vacation Salary],
                                 ISNULL([Adjustment from last payroll], 0) [Adjustment from last payroll],
                                 ISNULL([Adjustment of OT], 0) [Adjustment of OT],
                                 ISNULL([Adjustment of OT of Raise], 0) [Adjustment of OT of Raise],
                                 ISNULL([Adjustment of Raise], 0) [Adjustment of Raise],
                                 ISNULL([Double Time Pay], 0) [DoubleTimePay],
                                 ISNULL([Hourly Rate], 0) [HourlyRate],
                                 ISNULL([Overtime Hourly Rate], 0) [OvertimeHourlyRate],
                                 ISNULL([Sick Hourly Rate], 0) [Sick Hourly Rate],
                                 ISNULL([Travel Rate], 0) [Travel Rate],
                                 ISNULL([Vacation Hourly Rate], 0) [Vacation Hourly Rate]
                          FROM
                          (
                              SELECT ClientName,
                                     EmployeeId,
                                     EmployeeName,
                                     QBTPayRollTypeText,
                                     QBTHoursWorked AS TotalHoursWorked
                              FROM #Weekresult 
                          ) AS SS PIVOT(SUM(TotalHoursWorked) FOR QBTPayRollTypeText IN([Salary],
                                                                                        [Sick Salary],
                                                                                        [Vacation Salary],
                                                                                        [Adjustment from last payroll],
                                                                                        [Adjustment of OT],
                                                                                        [Adjustment of OT of Raise],
                                                                                        [Adjustment of Raise],
                                                                                        [Double Time Pay],
                                                                                        [Hourly Rate],
                                                                                        [Overtime Hourly Rate],
                                                                                        [Sick Hourly Rate],
                                                                                        [Travel Rate],
                                                                                        [Vacation Hourly Rate])) AS SS;
                 END;
             ELSE
                 BEGIN
                     SELECT * INTO #tmpBiWeekly FROM (
                          SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 CASE WHEN EM.IsSalaried = 1 THEN 0 ELSE ISNULL(QBTW.QBTHoursWorked, 0)END AS QBTHoursWorked,                                       
                                 ISNULL(QBTP.QBTPayRollTypeText, NULL) AS QBTPayRollTypeText
                                 ,QBTP.QBTPayRollTypeID
                                 ,FCM.ClientName,
                                 CAST(QBTW.QBTDated AS DATE) QBTDated,
						   QBT.QBTWeekNo
                          FROM QBTimesheet QBT WITH (NOLOCK)
                               LEFT JOIN dbo.QBTimesheetWorkedHours QBTW WITH (NOLOCK) ON QBTW.QBTimesheetID = QBT.QBTimesheetID
                               LEFT JOIN dbo.QBTPayRollTypeMaster QBTP WITH (NOLOCK) ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON em.EmploymentMasterID = QBT.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = QBT.ClientID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
                               INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                               INNER JOIN #ClientWeekNo CWN WITH (NOLOCK) ON CWN.FinanceClientID = FCM.FinanceClientID
                          WHERE QBT.QBTWeekNo BETWEEN CWN.Weekno AND CWN.Weekno + 1
                                --QBT.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno
                                AND QBTW.IsDeleted = 0
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND QBT.QBTYear = DATEPART(YEAR, @StartDate)
                                AND EM.WeeklyPayroll = @WeeklyPayroll
                               --AND EM.EmploymentMasterID = 3759
                                AND QBT.ClientID NOT IN(38, 45) -- Remove Abbott India and Kelly FSP Client
                               AND QBTW.FinanceTimeSheetStatusID IN(1, 2, 3, 4, 5, 6, 7, 13, 14, 18)
                          AND (((@IsSalaried > 0)
                                AND (EM.IsSalaried <> @IsSalaried
                                     OR EM.IsSalaried IS NULL))
                               OR ((@IsSalaried = 0)
                                   AND (1 = 1)))

                              UNION ALL                              

                          SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 CASE WHEN EM.IsSalaried = 1 THEN 0 ELSE ISNULL(QBTW.QBTHoursWorked, 0)END AS QBTHoursWorked,                                      
                                 ISNULL(QBTP.QBTPayRollTypeText, NULL) AS QBTPayRollTypeText,
                                 QBTP.QBTPayRollTypeID,
                                 FCM.ClientName,
                                 CAST(QBTW.QBTDated AS DATE) QBTDated
								 ,QBT.QBTWeekNo
                          FROM QBTimesheet QBT WITH (NOLOCK)
                               LEFT JOIN dbo.QBTimesheetWorkedHours QBTW WITH (NOLOCK) ON QBTW.QBTimesheetID = QBT.QBTimesheetID
                               LEFT JOIN dbo.QBTPayRollTypeMaster QBTP WITH (NOLOCK) ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON em.EmploymentMasterID = QBT.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = QBT.ClientID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
                               INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                               INNER JOIN #ClientWeekNo CWN WITH (NOLOCK) ON CWN.FinanceClientID = FCM.FinanceClientID
                          WHERE QBT.QBTWeekNo = CWN.Weekno + 1
                                --QBT.QBTWeekNo = @EndWeekno
                                AND QBTW.IsDeleted = 0
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND QBT.QBTYear = DATEPART(YEAR, @StartDate)
                                AND EM.WeeklyPayroll = 1
                                --AND EM.EmploymentMasterID = 3759
                                AND QBT.ClientID NOT IN(38, 45) -- Remove Abbott India and Kelly FSP Client
                               AND QBTW.FinanceTimeSheetStatusID IN(1, 2, 3, 4, 5, 6, 7, 13, 14, 18)
                          AND (((@IsSalaried > 0)
                                AND (EM.IsSalaried <> @IsSalaried
                                     OR EM.IsSalaried IS NULL))
                               OR ((@IsSalaried = 0)
                                   AND (1 = 1)))

							UNION ALL

							SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 0 AS QBTHoursWorked,
                                 '' AS QBTPayRollTypeText,
                                 0 as QBTPayRollTypeID,
                                 FCM.ClientName,
                                 NULL QBTDated,
								 0 as QBTWeekNo
                          FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                               LEFT OUTER JOIN
                          (
                              SELECT EmploymentOATXNID,
                                     EmploymentExpectedEndDate AS EEDate,
                                     ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                              FROM EmploymentEnd
                          ) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                       AND enddate.destrank = 1
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               LEFT JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                               INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = MS.SelectionID
                               INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                               INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                               INNER JOIN FinanceSourceProsClientMapping FSCM WITH (NOLOCK) ON FSCM.ClientID = RM.ClientID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
                          WHERE CONVERT(VARCHAR(6), OAM.OfferAcceptedStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
                                AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12)
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND EM.WeeklyPayroll = @WeeklyPayroll
                                AND RM.ClientID NOT IN(230, 233) -- Remove Abbott India and Kelly FSP Client									
                               AND (((@IsSalaried > 0)
                                     AND (EM.IsSalaried <> @IsSalaried
                                          OR EM.IsSalaried IS NULL))
                                    OR ((@IsSalaried = 0)
                                        AND (1 = 1)))
				      UNION ALL

                          SELECT DISTINCT
                                 EM.EmploymentMasterID,
                                 em.CandidateID,
                                 EM.EmployeeId,
                                 EM.PayrollConsultantName AS EmployeeName,
                                 0 AS QBTHoursWorked,
                                 '' AS QBTPayRollTypeText,
                                 0 as QBTPayRollTypeID,
                                 FCM.ClientName,
                                 NULL QBTDated,
								 0 as QBTWeekNo
                          FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                               INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                               LEFT OUTER JOIN
                          (
                              SELECT EmploymentOATXNID,
                                     EmploymentExpectedEndDate AS EEDate,
                                     ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                              FROM EmploymentEnd
                          ) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                       AND enddate.destrank = 1
                               INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
                               LEFT JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.EmploymentMasterID = EM.EmploymentMasterID
                               INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                               INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = MS.SelectionID
                               INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                               INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                               INNER JOIN FinanceSourceProsClientMapping FSCM WITH (NOLOCK) ON FSCM.ClientID = RM.ClientID
                               INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
                          WHERE CONVERT(VARCHAR(6), OAM.OfferAcceptedStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
                                AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12)
                                AND OAM.ContractTypeID <> @FilterID
                                AND OAM.HiringStatusID = 2
                                AND EM.WeeklyPayroll = 1
                                AND RM.ClientID NOT IN(230, 233) -- Remove Abbott India and Kelly FSP Client									
                               AND (((@IsSalaried > 0)
                                     AND (EM.IsSalaried <> @IsSalaried
                                          OR EM.IsSalaried IS NULL))
                                    OR ((@IsSalaried = 0)
                                        AND (1 = 1)))
                             ) AS tmp
                              

						--DROP TABLE #BiWeekresult
						Select DISTINCT EmploymentMasterID, ClientName,
                                 EmployeeId,
                                 EmployeeName, QBTPayRollTypeText, CASE WHEN QBTPayRollTypeID in (9,10) then CAST(0.00 as numeric(5,2)) ELSE CAST(QBTHoursWorked as numeric(5,2)) END  as QBTHoursWorked INTO #BiWeekresult  from #tmpBiWeekly 
							 --where --EmploymentMasterID = 3719 and 
							 --QBTPayRollTypeText <> ''

						


						 --Select * from #BiWeekresult
						  
						
						--DROP TABLE #TT
						; WITH X AS (
						 Select EmploymentMasterID, QBTWeekNo , CASE  WHEN SUM(QBTHoursWorked) > 40.0 then 40.00 else SUM(QBTHoursWorked) END  QBTHoursWorked, 
						  CASE  WHEN SUM(QBTHoursWorked) > 40 then SUM(QBTHoursWorked)-40 else 0.00 END OTHoursWorked
						  from #tmpBiWeekly  Where QBTPayRollTypeID in (9,10)  --Where QBTWeekNo <>  0 
						GROUP BY EmploymentMasterID, QBTWeekNo  
						)
						 Select X.EmploymentMasterID , 
								 SUM(CAST(x.QBTHoursWorked as NUMERIC(5,2))) as QBTHoursWorked, 
								 SUM(CAST(x.OTHoursWorked as NUMERIC(5,2))) as OTHoursWorked 
							 INTO #TT
						 FROM X --Where x.EmploymentMasterID = 3719  
						 GROUP BY X.EmploymentMasterID 

						 

						 UPDATE #BiWeekresult 
						 SET QBTHoursWorked = 
						  CAST((CASE WHEN #BiWeekresult.QBTPayRollTypeText = 'Hourly Rate' THEN   CAST( #TT.QBTHoursWorked  as numeric(5,2))  
							 when #BiWeekresult.QBTPayRollTypeText = 'Overtime Hourly Rate' THEN   CAST( #TT.OTHoursWorked  as numeric(5,2))  
							 ELSE 0.00 END 
							 ) as numeric(5,2))
						 FROM #TT Where #TT.EmploymentMasterID = #BiWeekresult.EmploymentMasterID
								 AND #BiWeekresult.QBTPayRollTypeText in ('Hourly Rate','Overtime Hourly Rate')
						  
						 --Select * from #BiWeekresult



						--	  SELECT QBTPayRollTypeText,EmployeeName,EmployeeId,ClientName,QBTPayRollTypeID,							  
      --                        CASE WHEN QBTPayRollTypeID=10 THEN SUM(QBTHoursWorked)
						--			   +( CASE WHEN (SELECT sum(QBTHoursWorked) FROM #tmpBiWeekly WHERE  EmployeeId=cc.EmployeeId AND QBTPayRollTypeID=9 AND QBTWeekNo=cc.QBTWeekNo )> 40 THEN 
						--			   (SELECT sum(QBTHoursWorked) FROM #tmpBiWeekly WHERE  EmployeeId=cc.EmployeeId AND QBTPayRollTypeID=9 AND QBTWeekNo=cc.QBTWeekNo)-40 ELSE 0 END)
      --                            WHEN QBTPayRollTypeID=9 THEN 
						--				CASE WHEN SUM(QBTHoursWorked)>40
						--					THEN 40
						--					ELSE 
						--						SUM(QBTHoursWorked)
						--					END
						--			ELSE
						--					SUM(QBTHoursWorked)

      --                           END AS QBTHoursWorked 
                              
      --                        --INTO #BiWeekresult 
						--FROM #tmpBiWeekly CC where EmploymentMasterID = 3719 
      --                        GROUP BY QBTPayRollTypeText,EmployeeName,EmployeeId,ClientName,QBTPayRollTypeID,QBTWeekNo

					 --Select * from #BiWeekresult where  EmployeeName = 'ELSHARKAWI, WALID'


							  SELECT ClientName,
                                 EmployeeId,
                                 EmployeeName,
                                 ISNULL([Salary], 0) [Salary],
                                 ISNULL([Sick Salary], 0) [Sick Salary],
                                 ISNULL([Vacation Salary], 0) [Vacation Salary],
                                 ISNULL([Adjustment from last payroll], 0) [Adjustment from last payroll],
                                 ISNULL([Adjustment of OT], 0) [Adjustment of OT],
                                 ISNULL([Adjustment of OT of Raise], 0) [Adjustment of OT of Raise],
                                 ISNULL([Adjustment of Raise], 0) [Adjustment of Raise],
                                 ISNULL([Double Time Pay], 0) [DoubleTimePay],
                                 ISNULL([Hourly Rate], 0) [HourlyRate],
                                 ISNULL([Overtime Hourly Rate], 0) [OvertimeHourlyRate],
                                 ISNULL([Sick Hourly Rate], 0) [Sick Hourly Rate],
                                 ISNULL([Travel Rate], 0) [Travel Rate],
                                 ISNULL([Vacation Hourly Rate], 0) [Vacation Hourly Rate]
                          FROM
                          (
                              SELECT ClientName,
                                     EmployeeId,
                                     EmployeeName,
                                     QBTPayRollTypeText,
                                     QBTHoursWorked AS TotalHoursWorked
                              FROM #BiWeekresult
                          ) AS SS PIVOT(SUM(TotalHoursWorked) FOR QBTPayRollTypeText IN([Salary],
                                                                                        [Sick Salary],
                                                                                        [Vacation Salary],
                                                                                        [Adjustment from last payroll],
                                                                                        [Adjustment of OT],
                                                                                        [Adjustment of OT of Raise],
                                                                                        [Adjustment of Raise],
                                                                                        [Double Time Pay],
                                                                                        [Hourly Rate],
                                                                                        [Overtime Hourly Rate],
                                                                                        [Sick Hourly Rate],
                                                                                        [Travel Rate],
                                                                                        [Vacation Hourly Rate])) AS SS;
                 END;             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 EXEC uspErrorHandling;
         END CATCH;
     END;

GO


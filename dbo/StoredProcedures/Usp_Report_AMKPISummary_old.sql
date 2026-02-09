CREATE PROCEDURE [Usp_Report_AMKPISummary_old] 

/*
Author		: SANDIP PATEL
Updated On	: 13/12/2017
Description	: Generate Account Manager KPI Summary for report.
Parameters	: 
Exec [Usp_Report_AMKPISummary] @AMID   = 3
			  ,@StartDate   = '2017-01-01 00:00:00.000'
			  ,@EndDate   = '2017-12-31 00:00:00.000'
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
             DECLARE @PYStartDate DATETIME= NULL, @PYEndDate DATETIME= NULL, @CalVal INT= 0, @CurPosition INT= 0, @CurReq INT= 0, @PYHires INT= 0, @PYHeadCnt INT= 0;
             
		   SELECT @CurPosition = SUM(RM.PositionsOpened), @CurReq = COUNT(1)
                 FROM RequirementMaster RM
                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                 WHERE CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                       AND rut.AccountManager = @AMID

             IF @Kpitype = 2
                 BEGIN
                     IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                         BEGIN
                             SET @PYStartDate = DATEADD(Month, -1, @StartDate);
                             SET @PYEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                     IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                         BEGIN
                             SET @PYStartDate = DATEADD(QUARTER, -1, @StartDate);
                             SET @PYEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                         BEGIN
                             SET @PYStartDate = DATEADD(YEAR, -1, @StartDate);
                             SET @PYEndDate = DATEADD(YEAR, -1, @EndDate);
                         END;;
                 END;
             ELSE
                 BEGIN
                     SET @PYStartDate = DATEADD(YEAR, -1, @StartDate);
                     SET @PYEndDate = DATEADD(YEAR, -1, @EndDate);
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
                 END;;


             Select @PYHires =
             (
                 SELECT COUNT(S.SelectionID)
                 FROM dbo.Selection AS S WITH (NOLOCK)
                      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                      INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                      LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                 WHERE SS.ActionID >= 7
                       AND Ms.actionTaken = 7
                       AND OAM.HiringStatusID = 2
                       AND CAST(ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) 
					   BETWEEN CAST(@PYStartDate AS DATE) 
					   AND CAST(@PYEndDate AS DATE)
                       AND UM.UserID = @AMID
                       AND UM.IsActive = 1
             ), @PYHeadCnt =
             (
                 SELECT COUNT(1)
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
                      LEFT OUTER JOIN
                 (
                     SELECT EmploymentOATXNID,
                            EmploymentExpectedEndDate AS EEDate,
                            ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                     FROM EmploymentEnd
                 ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                              AND enddate.destrank = 1
                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                 WHERE SS.ActionID = 7
                       AND MS.ActionTaken = 7
                       AND CL.ClientID <> 110
                       AND ClientAccountTypeID = 1
                       AND (HSM.HiringStatusID = 2)
                       AND (CONVERT(DATE, EmploymentStartDate) <= CONVERT(DATE, @PYEndDate)
                            AND CONVERT(DATE, enddate.EEDate) >= CONVERT(DATE, @PYStartDate))
                       AND UM.UserID = @AMID
                       AND UM.IsActive = 1
             );
             SELECT kcm.UserID,
                    kcm.AccountManager,
                    kcm.KpiLableText AS ActionText,
                    p.[Year] PreviousYear,
                    ISNULL(p.ActionCount, 0) AS PreviousYearCount,
                    cy.[Year] AS CurrentYear,
                    ISNULL(cy.ActionCount, 0) AS CurrentYearCount,
                    CASE
                        WHEN kcm.KpiLableID = 1
                        THEN CONVERT( DECIMAL(12, 0), (ISNULL(cy.ActionCount, 0) * 100 / CASE
                                                                                             WHEN CalculateType = 0
                                                                                             THEN(CONVERT(DECIMAL(12, 0), ((ISNULL(p.ActionCount, 0) * ISNULL(CONVERT(DECIMAL(12, 0), kcm.MonthlyValue), 0)) / 100), 0))
                                                                                             ELSE(ISNULL(CONVERT(DECIMAL(12, 0), kcm.MonthlyValue), 0) * @CalVal)
                                                                                         END))
                        WHEN kcm.KpiLableID = 2
                        THEN CONVERT(DECIMAL(12, 0), ((ISNULL(cy.ActionCount, 1) * 100) / CASE
                                                                                              WHEN(kcm.MonthlyValue * @CurPosition) > 0
                                                                                              THEN(kcm.MonthlyValue * @CurPosition)
                                                                                              ELSE 1
                                                                                          END))
                        WHEN kcm.KpiLableID = 3
                        THEN CONVERT(DECIMAL(12, 0), ((ISNULL(cy.ActionCount, 1) * 100) / CASE
                                                                                              WHEN(@CurReq * 0.20) > 0
                                                                                              THEN(@CurReq * 0.20)
                                                                                              ELSE 1
                                                                                          END))
                        WHEN kcm.KpiLableID = 4
                        THEN CONVERT(DECIMAL(12, 0), ((ISNULL(cy.ActionCount, 1) * 100) / CASE
                                                                                              WHEN(@CurPosition * 0.10) > 0
                                                                                              THEN(@CurPosition * 0.10)
                                                                                              ELSE 1
                                                                                          END))
                        WHEN kcm.KpiLableID = 5
                        THEN CONVERT(DECIMAL(12, 0), ((ISNULL(cy.ActionCount, 1) * 100) / CASE
                                                                                              WHEN(@PYHeadCnt + (@PYHeadCnt * 0.20)) > 0
                                                                                              THEN(@PYHeadCnt + (@PYHeadCnt * 0.20))
                                                                                              ELSE 1
                                                                                          END))
                    END AS ResultInPer,
                    ISNULL(CalculateType, 0),
                    CASE
                        WHEN kcm.KpiLableID = 1
                        THEN CASE
                                 WHEN CalculateType = 0
                                 THEN(CONVERT( DECIMAL(12, 0), ((ISNULL(p.ActionCount, 0) * ISNULL(CONVERT(DECIMAL(12, 0), kcm.MonthlyValue), 0)) / 100), 0))
                                 ELSE(ISNULL(CONVERT(DECIMAL(12, 0), kcm.MonthlyValue), 0) * @CalVal)
                             END  ---AS PlannedResult, -- PlannedResult = Goal

                        WHEN kcm.KpiLableID = 2
                        THEN CONVERT(DECIMAL(12, 0), (kcm.MonthlyValue * @CurPosition))
                        WHEN kcm.KpiLableID = 3
                        THEN CONVERT(DECIMAL(12, 0), (@CurReq * 0.20))
                        WHEN kcm.KpiLableID = 4
                        THEN CONVERT(DECIMAL(12, 0), (@CurPosition * 0.10))
                        WHEN kcm.KpiLableID = 5
                        THEN CONVERT(DECIMAL(12, 0), (@PYHeadCnt + (@PYHeadCnt * 0.20)))
                    END AS PlannedResult,
                    ISNULL(cy.ActionCount - p.ActionCount, 0) AS ActualResult, --ActualResult = YoY Growth In value
                    CAST((((100 * cy.ActionCount) / (CASE
                                                         WHEN p.ActionCount = 0
                                                              OR p.ActionCount IS NULL
                                                         THEN 1
                                                         ELSE p.ActionCount
                                                     END)) - 100) AS DECIMAL(12, 0)) AS ActualResultInPer    -- ActualResultInPer = YoY Growth In %
				
             FROM
             (
                 SELECT UM.UserID,
                        um.DisplayUserName AccountManager,
                        Year,
                        klm.KpiLableText,
                        CalculateType,
                        CalculationVal,
                        MonthlyValue,
                        klm.KpiLableID
                 FROM KpiConfigMaster KCM WITH (NOLOCK)
                      INNER JOIN KpiLableMaster KLM WITH (NOLOCK) ON klm.KpiLableID = kcm.KpiLableID
                      INNER JOIN PeriodTypeMaster PTM WITH (NOLOCK) ON ptm.PeriodTypeID = kcm.PeriodTypeID
                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = kcm.AccountManager
                 WHERE UM.UserID = @AMID
                       AND [YEAR] = YEAR(@StartDate)
             ) KCM
             LEFT JOIN
             (
                 SELECT UserID,
                        AccountManager,
                        [Year],
                        ActionText,
                        ActionCount
                 FROM
                 (
                     SELECT @AMID UserID,
                     (
                         SELECT DisplayUserName
                         FROM UserMaster UM WITH (NOLOCK)
                         WHERE um.UserID = @AMID
                     ) AccountManager,
                            YEAR(@StartDate) [Year],
                            Revenue = CAST(
                                          (
                                              SELECT SUM(([dbo].UDF_GetWorkDaysRemoveWeekend
                                                         (CASE
                                                              WHEN @StartDate >= E.EmploymentStartDate
                                                              THEN @StartDate
                                                              WHEN @StartDate <= E.EmploymentStartDate
                                                              THEN E.EmploymentStartDate
                                                          END,
                                                          CASE
                                                              WHEN @EndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @EndDate <= EEDate
                                                              THEN @EndDate
                                                          END
                                                         ) * 8) * (CASE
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
                                                                   END))
                                              FROM Employment E WITH (NOLOCK)
                                                   INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                                   INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                                   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                                                   INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                                   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                                   INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                   LEFT OUTER JOIN
                                              (
                                                  SELECT EmploymentOATXNID,
                                                         EmploymentExpectedEndDate AS EEDate,
                                                         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                                  FROM EmploymentEnd
                                              ) enddate ON enddate.EmploymentOATXNID = E.EmploymentOATXNID
                                                           AND enddate.destrank = 1
                                              WHERE CAST(EmploymentStartDate AS      DATE) <= CAST(@EndDate AS DATE)
                                                    AND CAST(enddate.EEDate AS DATE) >= CAST(@StartDate AS DATE)
                                                    AND RUT.AccountManager = @AMID
                                                    AND RM.ClientID <> 110
                                              GROUP BY RUT.AccountManager
                                          ) AS DECIMAL(12,0)),
                            Submission = CAST(
                                             (
                                                 SELECT COUNT(0)
                                                 FROM MultipleSelection AS MS WITH (NOLOCK)
                                                      INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                      INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                                                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                                                      INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                 WHERE MS.ActionTaken = 3
                                                       AND SM.SubmissionStatus IN(2)
                                                      AND SS.ActionID >= 3
                                                      AND SS.ActionID NOT IN(8, 9, 10)
                                                 AND CAST(MS.ActionTakenDate AS   DATE) BETWEEN CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
                                                 AND UM.UserID = @AMID
                                                 AND UM.IsActive = 1
                                             ) AS DECIMAL(12,0)),
                            [Interview] = CAST(
                                              (
                                                  SELECT COUNT(0)
                                                  FROM InterviewMaster IM WITH (NOLOCK)
                                                       INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                                                       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                                                       INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                                       INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                                       INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                       INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                  WHERE SS.ActionID >= 5
                                                        AND MS.ActionTaken = 5
                                                        AND CAST(IM.InterviewDateTime AS  DATE) BETWEEN CAST(ISNULL(@StartDate, IM.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, IM.InterviewDateTime) AS DATE)
                                                        AND UM.UserID = @AMID
                                                        AND UM.IsActive = 1
                                              ) AS DECIMAL(12,0)),
                            [Hires] = CAST(
                                          (
                                              SELECT COUNT(S.SelectionID)
                                              FROM dbo.Selection AS S WITH (NOLOCK)
                                                   INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                                                   INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                                   INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                                   INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                                                   INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                   INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                   INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                                   LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                                   LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                              WHERE SS.ActionID >= 7
                                                    AND Ms.actionTaken = 7
                                                    AND OAM.HiringStatusID = 2
                                                    AND CAST(ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS      DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate)) AS DATE)
                                                    AND UM.UserID = @AMID
                                                    AND UM.IsActive = 1
                                          ) AS DECIMAL(12,0)),
                            [Head Count] = CAST(
                                               (
                                                   SELECT COUNT(1)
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
                                                        LEFT OUTER JOIN
                                                   (
                                                       SELECT EmploymentOATXNID,
                                                              EmploymentExpectedEndDate AS EEDate,
                                                              ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                                       FROM EmploymentEnd
                                                   ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                                                AND enddate.destrank = 1
                                                        INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                        INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                   WHERE SS.ActionID = 7
                                                         AND MS.ActionTaken = 7
                                                         AND CL.ClientID <> 110
                                                         AND ClientAccountTypeID = 1
                                                         AND (HSM.HiringStatusID = 2)
                                                         AND (CONVERT( VARCHAR(6), EmploymentStartDate, 12) <= CONVERT(VARCHAR(6), CONVERT(DATE, @EndDate), 12)
                                                              AND CONVERT(VARCHAR(6), enddate.EEDate, 12) >= CONVERT(VARCHAR(6), CONVERT(DATE, @StartDate), 12))
                                                         AND UM.UserID = @AMID
                                                         AND UM.IsActive = 1
                                               ) AS DECIMAL(12,0))
                 ) p UNPIVOT(ActionCount FOR ActionText IN(Revenue,
                                                           Submission,
                                                           Interview,
                                                           Hires,
                                                           [Head Count])) AS unpvt
             ) CY ON CY.UserID = kcm.UserID
                     AND cy.ActionText = kcm.KpiLableText
                     AND kcm.Year = cy.Year
             LEFT JOIN
             (
                 SELECT UserID,
                        AccountManager,
                        [Year],
                        ActionText,
                        ActionCount
                 FROM
                 (
                     SELECT @AMID UserID,
                     (
                         SELECT DisplayUserName
                         FROM UserMaster UM WITH (NOLOCK)
                         WHERE um.UserID = @AMID
                     ) AccountManager,
                            YEAR(@PYStartDate) [Year],
                            Revenue = CAST(
                                          (
                                              SELECT SUM(([dbo].UDF_GetWorkDaysRemoveWeekend
                                                         (CASE
                                                              WHEN @PYStartDate >= E.EmploymentStartDate
                                                              THEN @PYStartDate
                                                              WHEN @PYStartDate <= E.EmploymentStartDate
                                                              THEN E.EmploymentStartDate
                                                          END,
                                                          CASE
                                                              WHEN @PYEndDate >= EEDate
                                                              THEN EEDate
                                                              WHEN @PYEndDate <= EEDate
                                                              THEN @PYEndDate
                                                          END
                                                         ) * 8) * (CASE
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
                                                                   END))
                                              FROM Employment E WITH (NOLOCK)
                                                   INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
                                                   INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                                   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                                                   INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                                   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                                                   INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                   LEFT OUTER JOIN
                                              (
                                                  SELECT EmploymentOATXNID,
                                                         EmploymentExpectedEndDate AS EEDate,
                                                         ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                                  FROM EmploymentEnd
                                              ) enddate ON enddate.EmploymentOATXNID = E.EmploymentOATXNID
                                                           AND enddate.destrank = 1
                                              WHERE CAST(EmploymentStartDate AS      DATE) <= CAST(@PYEndDate AS DATE)
                                                    AND CAST(enddate.EEDate AS DATE) >= CAST(@PYStartDate AS DATE)
                                                    AND RUT.AccountManager = @AMID
                                                    AND RM.ClientID <> 110
                                              GROUP BY RUT.AccountManager
                                          ) AS DECIMAL(12,0)),
                            Submission = CAST(
                                             (
                                                 SELECT COUNT(0)
                                                 FROM MultipleSelection AS MS WITH (NOLOCK)
                                                      INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                                      INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                                                      INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                                                      INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                                      INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                 WHERE MS.ActionTaken = 3
                                                       AND SM.SubmissionStatus IN(2)
                                                      AND SS.ActionID >= 3
                                                      AND SS.ActionID NOT IN(8, 9, 10)
                                                 AND CAST(MS.ActionTakenDate AS   DATE) BETWEEN CAST(ISNULL(@PYStartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@PYEndDate, MS.ActionTakenDate) AS DATE)
                                                 AND UM.UserID = @AMID
                                                 AND UM.IsActive = 1
                                             ) AS DECIMAL(12,0)),
                            [Interview] = CAST(
                                              (
                                                  SELECT COUNT(0)
                                                  FROM InterviewMaster IM WITH (NOLOCK)
                                                       INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                                                       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                                                       INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                                       INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                                       INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = S.RequirementID
                                                       INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = RUT.AccountManager
                                                  WHERE SS.ActionID >= 5
                                                        AND MS.ActionTaken = 5
                                                        AND CAST(IM.InterviewDateTime AS  DATE) BETWEEN CAST(ISNULL(@PYStartDate, IM.InterviewDateTime) AS DATE) AND CAST(ISNULL(@PYEndDate, IM.InterviewDateTime) AS DATE)
                                                        AND UM.UserID = @AMID
                                                        AND UM.IsActive = 1
                                              ) AS DECIMAL(12,0)),
                            [Hires] = CAST(@PYHires AS DECIMAL(12,0)), 
                            [Head Count] = CAST(@PYHeadCnt AS DECIMAL(12,0))
                 ) p UNPIVOT(ActionCount FOR ActionText IN(Revenue,
                                                           Submission,
                                                           Interview,
                                                           Hires,
                                                           [Head Count])) AS unpvt
             ) P ON p.UserID = KCM.UserID
                    AND p.ActionText = cy.ActionText;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


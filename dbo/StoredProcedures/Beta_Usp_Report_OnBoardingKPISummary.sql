CREATE PROCEDURE [Beta_Usp_Report_OnBoardingKPISummary] 

/*-----------------------------------------------------------
Author		: Sweta Rana
Creadted On	: 6-12-2019
Description	: Generate Rangam Cares KPI Summary for report.
Parameters	: 
Exec [dbo].[Beta_Usp_Report_OnBoardingKPISummary] 244, 
			  @StartDate   = '2019-09-01',
			  @EndDate   = '2019-09-30',
			 @Kpitype= 1,
			@CompanyID= 1,
			@ReportTypeID=25


-- Days To Clear 
-- Get All the Days to Clear for each of the User Date wise 
-- For Ashita , its AVg of all the executive under her


-- Audit Pass
-- THis is to be calcultaed for Aashita and PrakashChavda
-- Get all the OfferAccepted of executive under Aashita , check if Final Audit pass id done
-- If Yes  get number of days required for Process 
-- Average of each is Audit pass KPI for Aashita


-- CandidateSatisfaction
-- Get From OnBoarding Survey
-- Q2.  Question ID 10 IN SurveyQuestion
--IF OfferedAswer is 23 - 100%
--IF OfferedAswer is 23 - 95%
-- ELSE 0
-- Q3.  Question ID 11 IN SurveyQuestion
--IF OfferedAswer is 27 - 100%
--IF OfferedAswer is 28 - 95%
-- ELSE 0
-- Get All the CandidateSatisfaction for each of the User Date wise 
-- For Ashita , its AVg of all the executive under her

--Escalation 
-- Get Total Escalation
-- Onboarding Team Escalation must be 5 % , IF it is more than 5% it Hit the KPI of Aashita as 2 % of 10% 
-- For each Member is Divide 7 % as ClientWise and if Abott has 2 Escaltion which is handled by sanju then it must effect sanju's KPI


---------------------------------------------------------------*/
@UserID    INT      = 0,
@StartDate DATETIME = NULL, ---'2019-01-01 00:00:00.000', --'2018-01-01'	   
@EndDate   DATETIME = NULL, ---'2019-12-31 00:00:00.000',--'2018-01-31'
@Kpitype   INT      = 0,
@CompanyID TINYINT  = 1,
@ReportTypeID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
              DECLARE @PYearStartDate DATETIME= NULL, @PYearEndDate DATETIME= NULL, @CalVal INT= 0;
			 DECLARE @RoleID INT= 0;
             SET @RoleID =
             (
                 SELECT RoleID
                 FROM UserMaster
                 WHERE UserID = @UserID
             );
             IF @Kpitype = 2
                 BEGIN
                     IF DATEDIFF(day, @StartDate, @EndDate) <= 31
                         BEGIN
                             SET @PYearStartDate = DATEADD(Month, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                     IF DATEDIFF(day, @StartDate, @EndDate) BETWEEN 32 AND 93
                         BEGIN
                             SET @PYearStartDate = DATEADD(QUARTER, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(day, -1, @StartDate);
                         END;
                     ELSE
                         BEGIN
                             SET @PYearStartDate = DATEADD(YEAR, -1, @StartDate);
                             SET @PYearEndDate = DATEADD(YEAR, -1, @EndDate);
                         END;;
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
                 END;;
             IF OBJECT_ID('tempdb..#CurrentYeartempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #CurrentYeartempCount;
                 END;
             CREATE TABLE #CurrentYeartempCount
             (UserID                INT,
              Username              VARCHAR(50),
              Years                 INT,
              DaysToClear           FLoat,
              AuditPass             FLoat,
              CandidateSatisfaction FLoat,
              Escalation            FLoat,
              TotalCount            FLoat
             );
             IF OBJECT_ID('tempdb..#PreYeartempCount') IS NOT NULL
                 BEGIN
                     DROP TABLE #PreYeartempCount;
                 END;
             CREATE TABLE #PreYeartempCount
             (UserID                INT,
              Username              VARCHAR(50),
              Years                 INT,
              DaysToClear           FLoat,
              AuditPass             FLoat,
              CandidateSatisfaction FLoat,
              Escalation            FLoat,
              TotalCount            FLoat
             );
		
				    
             --- Current Year -- 	    
             --- ON-BOARDING KPI ----
             --- START -------
             --- DAYS TO CLEAR ---
             --- START----
             --- Current Year -- 	    
             --- ON-BOARDING KPI ----
             --- START -------
             --- DAYS TO CLEAR ---
             --- START----
             ;WITH DaysToClearDetails
                  AS (SELECT s.CandidateID,
                             UR.UserID,
                             ISNULL(CASE
                                        WHEN OBSTxn.OnBoardingStatusID = 2
                                        THEN(((DATEDIFF(dd, OAM.CreatedDate, GETDATE()) + 0)-(DATEDIFF(wk, OAM.CreatedDate, GETDATE()) * 2)-(CASE
                                                                                                                                                 WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday'
                                                                                                                                                 THEN 1
                                                                                                                                                 ELSE 0
                                                                                                                                             END)-(CASE
                                                                                                                                                       WHEN DATENAME(dw, GETDATE()) = 'Saturday'
                                                                                                                                                       THEN 1
                                                                                                                                                       ELSE 0
                                                                                                                                                   END))-ISNULL(OnHoldTotalDay, 0))
                                        WHEN OBSTxn.ModifiedDate IS NOT NULL
                                        THEN(((DATEDIFF(dd, OAM.CreatedDate, OBSTxn.ModifiedDate) + 0)-(DATEDIFF(wk, OAM.CreatedDate, OBSTxn.ModifiedDate) * 2)-(CASE
                                                                                                                                                                     WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday'
                                                                                                                                                                     THEN 1
                                                                                                                                                                     ELSE 0
                                                                                                                                                                 END)-(CASE
                                                                                                                                                                           WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday'
                                                                                                                                                                           THEN 1
                                                                                                                                                                           ELSE 0
                                                                                                                                                                       END))-ISNULL(OnHoldTotalDay, 0))
                                    END, 0) AS DaysToClear
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1 --query for subtract onhold days
                           LEFT JOIN
                      (
                          SELECT OnHoldTotalDay = ISNULL(SUM(OnHoldDays.OnHoldDayCnt), 0),
                                 OnHoldDays.OfferAcceptedID
                          FROM
                          (
                              SELECT OfferAcceptedID,
                                     CreatedDate = CONVERT(  VARCHAR, CreatedDate, 110),
                                     ModifiedDate = CONVERT( VARCHAR, ModifiedDate, 110),
                                     OnHoldDayCnt = ((DATEDIFF(dd, CONVERT( VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)-(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)-(CASE
                                                                                                                                                                                                                                                   WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday'
                                                                                                                                                                                                                                                   THEN 1
                                                                                                                                                                                                                                                   ELSE 0
                                                                                                                                                                                                                                               END)-(CASE
                                                                                                                                                                                                                                                         WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday'
                                                                                                                                                                                                                                                         THEN 1
                                                                                                                                                                                                                                                         ELSE 0
                                                                                                                                                                                                                                                     END))
                              FROM OnBoardingStatusTxn aa
                              WHERE aa.OnBoardingStatusID = 4
                              GROUP BY OfferAcceptedID,
                                       CONVERT( VARCHAR, CreatedDate, 110),
                                       CONVERT( VARCHAR, ModifiedDate, 110)
                          ) OnHoldDays
                          GROUP BY OnHoldDays.OfferAcceptedID
                      ) OnHold ON OnHold.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25 -- Onboarding Role
                            --AND UR.UserID = @UserID
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate))
					   
                      --AND UR.UserID = @UserID
					   
                      )
                  SELECT DCD.UserID,
                         DaysToClear AS TotalDaysToClear,
                  (
                      SELECT CASE
                                 WHEN DaysToClear < 5
                                 THEN 70.00
                                 WHEN(DaysToClear > = 5
                                      AND DaysToClear <= 7)
                                 THEN CAST(((95.00 * 70.00) / 100.00) AS VARCHAR)
                                 WHEN(DaysToClear = 8)
                                 THEN CAST(((80.00 * 70.00) / 100.00) AS VARCHAR)
                                 ELSE 0
                             END
                  ) AS DaysToClearPercentage,
                         ParentUserID
                  INTO #DaysToClear
                  FROM DaysToClearDetails DCD
                       LEFT JOIN UserReportAuthority URA ON URA.UserID = DCD.UserID;

             ---DAYS TO CLEAR ---
             -- END----
             --AUDIT PASS---
             --- START ----
             ;WITH ClientHiringDocsDetails
                  AS (SELECT ClientHiringDocumentID,
                             UR.UserID,
                             EOAT.EmploymentOATXNID,
                             RM.ClientID,
                             S.SelectionID,
                             S.CandidateID,
                             CHD.ClientDocumentOnContractID,
                             CASE
                                 WHEN FinalAuditCompleteDate IS NULL
                                 THEN 0
                                 ELSE
                      (
                          SELECT dbo.UDF_GetWorkDaysRemoveWeekend(OAM.CreatedDate, FinalAuditCompleteDate)
                      )
                             END AS DaysToComplete,
                             OAM.OfferAcceptedID
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                           LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           RIGHT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate))
             --AND UR.UserID = @UserID

             ),
                  Clienthiringdocs
                  AS (SELECT UserID,
                             CHDID.EmploymentOATXNID,
                             CHDID.OfferAcceptedID,
                             CHDID.ClientID,
                             COUNT(1) AS TotalDocs,
                             SUM(CASE
                                     WHEN CHD.IsDocumentVerified = 1
                                     THEN 1.00
                                     ELSE 0.00
                                 END) AS TotalVerifiedDocs,
                      (
                          SELECT COUNT(DM.DocumentName)
                          FROM dbo.DocumentMaster AS DM WITH (NOLOCK)
                               INNER JOIN dbo.ClientDocumentOnContract AS CDM WITH (NOLOCK) ON CDM.DocumentID = DM.DocumentID
                               INNER JOIN dbo.ClientContractTypeDocument AS CDMC WITH (NOLOCK) ON CDMC.ClientContractTypeDocumentID = CDM.ClientContractTypeDocumentID
                          WHERE CDMC.ClientID = CHDID.ClientID
                      ) AS TotalClientDocs,
                             (SUM(CASE
                                      WHEN CHDID.ClientDocumentOnContractID IS NOT NULL
                                      THEN 1.00
                                      ELSE 0.00
                                  END)) AS TotalMappedClientDocs,
                             SUM(DaysToComplete) AS FinalDaysToComplete
                      FROM ClientHiringDocsDetails CHDID
                           LEFT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHDID.ClientHiringDocumentID = CHD.ClientHiringDocumentID
                      --Where UserID = @UserID
                      GROUP BY UserID,
                               CHDID.EmploymentOATXNID,
                               CHDID.ClientID,
                               CHDID.OfferAcceptedID)
                  SELECT CHD.UserID,
                         CHD.OfferAcceptedID,
                         AuditPass =
                  (
                      SELECT CASE
                                 WHEN TotalMappedClientDocs = TotalClientDocs
                                 THEN CASE
                                          WHEN TotalVerifiedDocs = TotalClientDocs
                                          THEN CASE
                                                   WHEN FinalDaysToComplete <= 5.00
                                                   THEN 10.00
                                                   ELSE 0.00
                                               END
                                          ELSE 0.00
                                      END
                                 ELSE 0.00
                             END
                  ),
                         ParentUserID
                  INTO #FinalAuditOfDocuments
                  FROM Clienthiringdocs CHD WITH (NOLOCK)
                       LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = CHD.UserID;
		    
             --AUDIT PASS---
             --- END ----    
             ----CANDIDATE SATISFACTION -----
             ----START -----	   
            ; WITH CandidateSatisfactionDetails
                  AS (SELECT DISTINCT
                             S.CandidateID,
                             OBETUM.UserID,
                             OBETUM.DisplayUserName
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
                           INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN UserMaster OBETUM WITH (NOLOCK) ON OBET.UserID = OBETUM.UserID
                           LEFT JOIN UserRoles UM WITH (NOLOCK) ON UM.UserID = OBETUM.UserID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UM.RoleID = 25
                            AND UM.UserID = OBETUM.UserID
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate))
                      --AND UM.UserID = @UserID
                      ),
                  CandidateSatisfaction
                  AS (SELECT CSD.CandidateID,
                             CRW.SurveyOfferedAnswerID,
                             SQ.SurveyQuestionID
                      FROM CandidateSatisfactionDetails CSD
                           LEFT JOIN CandidateRepliedWith CRW WITH (NOLOCK) ON CSD.CandidateID = CRW.CandidateID
                           LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON CRW.SurveyQuestionID = SQ.SurveyQuestionID
                           LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQ.SurveyQuestionID = SQA.SurveyQuestionID
                      WHERE CRW.SurveyQuestionID IN(10, 11))
                  SELECT DISTINCT
                         CSDT.CandidateID,
                         SurveyQuestionID,
                         SurveyOfferedAnswerID,
                         CSDT.UserID,
                         DisplayUserName,
                         SatisfactionPercentage =
                  (
                      SELECT CASE
                                 WHEN SurveyOfferedAnswerID IS NOT NULL
                                 THEN CASE
                                          WHEN SurveyQuestionID IS NOT NULL
                                               AND SurveyQuestionID = 10
                                          THEN CASE
                                                   WHEN SurveyOfferedAnswerID = 23
                                                   THEN CAST(10.00 AS FLOAT)
                                                   WHEN SurveyOfferedAnswerID = 24
                                                   THEN CAST((95.00 * 10.00) / 100.00 AS FLOAT)
                                                   ELSE 0
                                               END
                                          ELSE CASE
                                                   WHEN SurveyQuestionID IS NOT NULL
                                                        AND SurveyQuestionID = 11
                                                   THEN CASE
                                                            WHEN SurveyOfferedAnswerID = 26
                                                            THEN CAST(10.00 AS FLOAT)
                                                            WHEN SurveyOfferedAnswerID = 27
                                                            THEN CAST((95.00 * 10.00) / 100.00 AS FLOAT)
                                                            ELSE 0
                                                        END
                                                   ELSE 0
                                               END
                                      END
                                 ELSE 0
                             END
                  ),
                         ParentUserID
                  INTO #FinalCandidateSatisfaction
                  FROM CandidateSatisfactionDetails CSDT
                       LEFT JOIN CandidateSatisfaction CS ON CSDT.CandidateID = CS.CandidateID
                       LEFT JOIN UserReportAuthority URA ON URA.UserID = CSDT.UserID;
             --Where CSDT.UserID = @UserID
             ----CANDIDATE SATISFACTION -----
             ---END-------
             -----ESCALATION-----
             -----START--------

             ;WITH EscalationDetails
                  AS (
                  --OnBoarding Team Escalation must be 5%
                  SELECT TotalCount =
                  (
                      SELECT COUNT(1)
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE CAST(CCR.CreatedDate AS               DATE) BETWEEN @StartDate AND @EndDate
                  ),
                         MaxCount =
                  (
                      SELECT(CAST(COUNT(1) AS FLOAT) * 5.00) / 100.00 AS MaxCount
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE CAST(CCR.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate
                  ),
                         OnBoardingTeamEscalation =
                  (
                      SELECT COUNT(1)
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE DepartmentID = 25
                            AND CAST(CCR.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate
                  ))
                  -- Department ID 25 -- OnBoarding Team
	   
	    
                  SELECT UM.UserID AS UserID,
                         URA.ParentUserID,
                         ParentEscalation =
                  (
                      SELECT CASE
                                 WHEN OnBoardingTeamEscalation > MaxCount
                                 THEN((OnBoardingTeamEscalation - MaxCount) * 0.1)
                                 ELSE 0.00
                             END
                      FROM EscalationDetails
                  ),
                         MaxCount =
                  (
                      SELECT TOP 1 MaxCount
                      FROM EscalationDetails
                  ),
                         OnBoardingTeamEscalation =
                  (
                      SELECT TOP 1 OnBoardingTeamEscalation
                      FROM EscalationDetails
                  )
                  INTO #Escalation
                  FROM UserMaster UM WITH (NOLOCK)
                       LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                       LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
                  WHERE UR.RoleID = 25
                        AND URA.ParentUserID = @UserID;
             ;WITH UserEscalation
                  AS (SELECT ROUND(CAST(COUNT(DISTINCT(CCR.CustomerComplainRegisterID)) AS FLOAT), 2) AS Complaintscounts,
                             UM.UserID
                      FROM OnBoardingExecutiveTxn OBE
                           LEFT JOIN OfferAcceptedMaster OAM ON OAM.OfferAcceptedID = OBE.OfferAcceptedID
                           LEFT JOIN OfferAcceptedTXN OAT ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN MultipleSelection MS ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           LEFT JOIN Selection S ON S.SelectionID = MS.SelectionID
                           LEFT JOIN RequirementMaster RM ON RM.RequirementID = S.RequirementID
                           LEFT JOIN ClientMaster CM ON CM.ClientID = RM.ClientID
                           LEFT JOIN CustomerComplainRegister CCR ON CCR.ClientID = CM.ClientID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON OBE.UserID = UM.UserID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
                      WHERE UR.RoleID = 25
                            AND CCR.ClientID IS NOT NULL
                            AND CCR.DepartmentID = 25
                      GROUP BY UM.UserID),
                  TotalOnBoarding
                  AS (SELECT ROUND(CAST(COUNT(1) AS FLOAT), 2) AS OnboardingCounts,
                             OBE.UserID
                      FROM OnBoardingStatusTxn OBS
                           LEFT JOIN OnBoardingExecutiveTxn OBE ON OBE.OfferAcceptedID = OBS.OfferAcceptedID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON OBE.UserID = UM.UserID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
                      WHERE UR.RoleID = 25
                      GROUP BY OBE.UserID)
                  SELECT TOB.UserID,
                         (10 * ((ROUND(CAST(SUM(UEC.Complaintscounts) AS FLOAT), 2) * 100.00) / ROUND(CAST(SUM(TOB.OnboardingCounts) AS FLOAT), 2))) / 100 AS FinalEscalation
                  INTO #FinalEscalation
                  FROM UserEscalation UEC WITH (NOLOCK)
                       LEFT JOIN TotalOnBoarding TOB WITH (NOLOCK) ON TOB.UserID = UEC.UserID
                  GROUP BY TOB.UserID; 


             ----------------------FINAL Query------------------

             INSERT INTO #CurrentYeartempCount
             (UserID,
              Username,
              Years,
              DaysToClear,
              AuditPass,
              CandidateSatisfaction,
              Escalation,
              TotalCount
             )
                    SELECT DTC.UserID,
                           UM.DisplayUserName,
                           Years = DATEPART(YEAR, @EndDate),
                           ISNULL(ROUND(CAST(AVG(DaysToClearPercentage) AS FLOAT), 2), 0) AS DaysToClear,
                           ISNULL(ROUND(CAST(AVG(AuditPass) AS FLOAT), 2), 0) AS AuditPass,
                           ISNULL(ROUND(CAST(AVG(SatisfactionPercentage) AS FLOAT), 2), 0) AS CandidateSatisfaction,
                           ISNULL(ROUND(CAST(AVG(FinalEscalation) AS FLOAT), 2), 0) AS Escalation,
                           COUNT(1) AS TotalCount
                    FROM UserMaster UM
                         INNER JOIN UserRoles UR ON UR.UserID = UM.UserID
                         INNER JOIN #DaysToClear DTC ON DTC.UserID = UM.UserID
                         INNER JOIN #FinalAuditOfDocuments FAD ON DTC.UserID = UM.UserID
                         INNER JOIN #FinalCandidateSatisfaction FCS ON DTC.UserID = UM.UserID
                         INNER JOIN #FinalEscalation FE ON DTC.UserID = UM.UserID
                    WHERE UR.RoleID = 25
                          AND UM.UserID = @UserID
                          AND @RoleID <> 5
                    GROUP BY DTC.UserID,
                             UM.DisplayUserName
                    UNION ALL
                    SELECT DTC.ParentUserID AS UserID,
                           UM.DisplayUserName,
                           Years = DATEPART(YEAR, @EndDate),
                           ISNULL(ROUND(CAST(AVG(DaysToClearPercentage) AS FLOAT), 2), 0) AS DaysToClear,
                           ISNULL(ROUND(CAST(AVG(AuditPass) AS FLOAT), 2), 0) AS AuditPass,
                           ISNULL(ROUND(CAST(AVG(SatisfactionPercentage) AS FLOAT), 2), 0) AS CandidateSatisfaction,
                           ISNULL(ROUND(CAST(AVG(ParentEscalation) AS FLOAT), 2), 0) AS Escalation,
                           COUNT(1) AS TotalCount
                    FROM UserMaster UM
                         INNER JOIN #DaysToClear DTC ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #FinalAuditOfDocuments FAD ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #FinalCandidateSatisfaction FCS ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #Escalation ESC ON DTC.ParentUserID = UM.UserID
                    WHERE UM.UserID = @UserID
                          AND @RoleID = 5
                    GROUP BY DTC.ParentUserID,
                             UM.DisplayUserName;

             --ON-BOARDING KPI----
             -----END-----
             --- Previous Year -- 	    
             --- ON-BOARDING KPI ----
             --- START -------
             --- DAYS TO CLEAR ---
             --- START----
            ;WITH PDaysToClearDetails
                  AS (SELECT s.CandidateID,
                             UR.UserID,
                             ISNULL(CASE
                                        WHEN OBSTxn.OnBoardingStatusID = 2
                                        THEN(((DATEDIFF(dd, OAM.CreatedDate, GETDATE()) + 0)-(DATEDIFF(wk, OAM.CreatedDate, GETDATE()) * 2)-(CASE
                                                                                                                                                 WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday'
                                                                                                                                                 THEN 1
                                                                                                                                                 ELSE 0
                                                                                                                                             END)-(CASE
                                                                                                                                                       WHEN DATENAME(dw, GETDATE()) = 'Saturday'
                                                                                                                                                       THEN 1
                                                                                                                                                       ELSE 0
                                                                                                                                                   END))-ISNULL(OnHoldTotalDay, 0))
                                        WHEN OBSTxn.ModifiedDate IS NOT NULL
                                        THEN(((DATEDIFF(dd, OAM.CreatedDate, OBSTxn.ModifiedDate) + 0)-(DATEDIFF(wk, OAM.CreatedDate, OBSTxn.ModifiedDate) * 2)-(CASE
                                                                                                                                                                     WHEN DATENAME(dw, OAM.CreatedDate) = 'Sunday'
                                                                                                                                                                     THEN 1
                                                                                                                                                                     ELSE 0
                                                                                                                                                                 END)-(CASE
                                                                                                                                                                           WHEN DATENAME(dw, OBSTxn.ModifiedDate) = 'Saturday'
                                                                                                                                                                           THEN 1
                                                                                                                                                                           ELSE 0
                                                                                                                                                                       END))-ISNULL(OnHoldTotalDay, 0))
                                    END, 0) AS DaysToClear
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1 --query for subtract onhold days
                           LEFT JOIN
                      (
                          SELECT OnHoldTotalDay = ISNULL(SUM(OnHoldDays.OnHoldDayCnt), 0),
                                 OnHoldDays.OfferAcceptedID
                          FROM
                          (
                              SELECT OfferAcceptedID,
                                     CreatedDate = CONVERT(  VARCHAR, CreatedDate, 110),
                                     ModifiedDate = CONVERT( VARCHAR, ModifiedDate, 110),
                                     OnHoldDayCnt = ((DATEDIFF(dd, CONVERT( VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) + 1)-(DATEDIFF(wk, CONVERT(VARCHAR, CreatedDate, 110), CONVERT(VARCHAR, ModifiedDate, 110)) * 2)-(CASE
                                                                                                                                                                                                                                                   WHEN DATENAME(dw, CONVERT(VARCHAR, CreatedDate, 110)) = 'Sunday'
                                                                                                                                                                                                                                                   THEN 1
                                                                                                                                                                                                                                                   ELSE 0
                                                                                                                                                                                                                                               END)-(CASE
                                                                                                                                                                                                                                                         WHEN DATENAME(dw, CONVERT(VARCHAR, ModifiedDate, 110)) = 'Saturday'
                                                                                                                                                                                                                                                         THEN 1
                                                                                                                                                                                                                                                         ELSE 0
                                                                                                                                                                                                                                                     END))
                              FROM OnBoardingStatusTxn aa
                              WHERE aa.OnBoardingStatusID = 4
                              GROUP BY OfferAcceptedID,
                                       CONVERT( VARCHAR, CreatedDate, 110),
                                       CONVERT( VARCHAR, ModifiedDate, 110)
                          ) OnHoldDays
                          GROUP BY OnHoldDays.OfferAcceptedID
                      ) OnHold ON OnHold.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25
                            --AND UR.UserID = @UserID
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate))
					   
                      --AND UR.UserID = @UserID
					   
                      )
                  SELECT DCD.UserID,
                         DaysToClear AS TotalDaysToClear,
                  (
                      SELECT CASE
                                 WHEN DaysToClear < 5
                                 THEN 70.00
                                 WHEN(DaysToClear > = 5
                                      AND DaysToClear <= 7)
                                 THEN CAST(((95.00 * 70.00) / 100.00) AS VARCHAR)
                                 WHEN(DaysToClear = 8)
                                 THEN CAST(((80.00 * 70.00) / 100.00) AS VARCHAR)
                                 ELSE 0
                             END
                  ) AS DaysToClearPercentage,
                         ParentUserID
                  INTO #PDaysToClear
                  FROM PDaysToClearDetails DCD
                       LEFT JOIN UserReportAuthority URA ON URA.UserID = DCD.UserID;

             ---DAYS TO CLEAR ---
             -- END----
             --AUDIT PASS---
             --- START ----
             ;WITH PClientHiringDocsDetails
                  AS (SELECT ClientHiringDocumentID,
                             UR.UserID,
                             EOAT.EmploymentOATXNID,
                             RM.ClientID,
                             S.SelectionID,
                             S.CandidateID,
                             CHD.ClientDocumentOnContractID,
                             CASE
                                 WHEN FinalAuditCompleteDate IS NULL
                                 THEN 0
                                 ELSE
                      (
                          SELECT dbo.UDF_GetWorkDaysRemoveWeekend(OAM.CreatedDate, FinalAuditCompleteDate)
                      )
                             END AS DaysToComplete,
                             OAM.OfferAcceptedID
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 Createdby,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = OBET.UserID
                           LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           RIGHT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UR.RoleID = 25
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate))
             --AND UR.UserID = @UserID

             ),
                  PClienthiringdocs
                  AS (SELECT UserID,
                             CHDID.EmploymentOATXNID,
                             CHDID.OfferAcceptedID,
                             CHDID.ClientID,
                             COUNT(1) AS TotalDocs,
                             SUM(CASE
                                     WHEN CHD.IsDocumentVerified = 1
                                     THEN 1.00
                                     ELSE 0.00
                                 END) AS TotalVerifiedDocs,
                      (
                          SELECT COUNT(DM.DocumentName)
                          FROM dbo.DocumentMaster AS DM WITH (NOLOCK)
                               INNER JOIN dbo.ClientDocumentOnContract AS CDM WITH (NOLOCK) ON CDM.DocumentID = DM.DocumentID
                               INNER JOIN dbo.ClientContractTypeDocument AS CDMC WITH (NOLOCK) ON CDMC.ClientContractTypeDocumentID = CDM.ClientContractTypeDocumentID
                          WHERE CDMC.ClientID = CHDID.ClientID
                      ) AS TotalClientDocs,
                             (SUM(CASE
                                      WHEN CHDID.ClientDocumentOnContractID IS NOT NULL
                                      THEN 1.00
                                      ELSE 0.00
                                  END)) AS TotalMappedClientDocs,
                             SUM(DaysToComplete) AS FinalDaysToComplete
                      FROM PClientHiringDocsDetails CHDID
                           LEFT JOIN ClientHiringDocument CHD WITH (NOLOCK) ON CHDID.ClientHiringDocumentID = CHD.ClientHiringDocumentID
                      --Where UserID = @UserID
                      GROUP BY UserID,
                               CHDID.EmploymentOATXNID,
                               CHDID.ClientID,
                               CHDID.OfferAcceptedID)
                  SELECT CHD.UserID,
                         CHD.OfferAcceptedID,
                         AuditPass =
                  (
                      SELECT CASE
                                 WHEN TotalMappedClientDocs = TotalClientDocs
                                 THEN CASE
                                          WHEN TotalVerifiedDocs = TotalClientDocs
                                          THEN CASE
                                                   WHEN FinalDaysToComplete <= 5.00
                                                   THEN 10.00
                                                   ELSE 0.00
                                               END
                                          ELSE 0.00
                                      END
                                 ELSE 0.00
                             END
                  ),
                         ParentUserID
                  INTO #PFinalAuditOfDocuments
                  FROM PClienthiringdocs CHD WITH (NOLOCK)
                       LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = CHD.UserID;
		    
             --AUDIT PASS---
             --- END ----    
             ----CANDIDATE SATISFACTION -----
             ----START -----	   
            ; WITH PCandidateSatisfactionDetails
                  AS (SELECT DISTINCT
                             S.CandidateID,
                             OBETUM.UserID,
                             OBETUM.DisplayUserName
                      FROM Selection S WITH (NOLOCK)
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON RUT.AccountManager = AM.UserID
                           INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                           LEFT JOIN
                      (
                          SELECT OfferAcceptedID,
                                 ISNULL(ModifiedDate, CreatedDate) AS ModifiedDate,
                                 OnBoardingStatusID,
                                 ROW_NUMBER() OVER(PARTITION BY OfferAcceptedID ORDER BY ISNULL(ModifiedDate, CreatedDate) DESC) destrank
                          FROM OnBoardingStatusTxn WITH (NOLOCK)
                      ) OBSTxn ON OBSTxn.OfferAcceptedID = OAM.OfferAcceptedID
                                  AND OBSTxn.destrank = 1
                           LEFT JOIN OnBoardingExecutiveTxn OBET WITH (NOLOCK) ON OBET.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN UserMaster OBETUM WITH (NOLOCK) ON OBET.UserID = OBETUM.UserID
                           LEFT JOIN UserRoles UM WITH (NOLOCK) ON UM.UserID = OBETUM.UserID
                           LEFT JOIN OnBoardingStatusMaster OBETST WITH (NOLOCK) ON OBETST.OnBoardingStatusID = OBSTxn.OnBoardingStatusID
                      WHERE SS.CompanyID = @CompanyID
                            AND SS.ActionID = 7
                            AND MS.ActionTaken = 7
                            AND HSM.HiringStatusID = 1
                            AND UM.RoleID = 25
                            AND UM.UserID = OBETUM.UserID
                            AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate))
                      --AND UM.UserID = @UserID
                      ),
                  PCandidateSatisfaction
                  AS (SELECT CSD.CandidateID,
                             CRW.SurveyOfferedAnswerID,
                             SQ.SurveyQuestionID
                      FROM PCandidateSatisfactionDetails CSD
                           LEFT JOIN CandidateRepliedWith CRW WITH (NOLOCK) ON CSD.CandidateID = CRW.CandidateID
                           LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON CRW.SurveyQuestionID = SQ.SurveyQuestionID
                           LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQ.SurveyQuestionID = SQA.SurveyQuestionID
                      WHERE CRW.SurveyQuestionID IN(10, 11))
                  SELECT DISTINCT
                         CSDT.CandidateID,
                         SurveyQuestionID,
                         SurveyOfferedAnswerID,
                         CSDT.UserID,
                         DisplayUserName,
                         SatisfactionPercentage =
                  (
                      SELECT CASE
                                 WHEN SurveyOfferedAnswerID IS NOT NULL
                                 THEN CASE
                                          WHEN SurveyQuestionID IS NOT NULL
                                               AND SurveyQuestionID = 10
                                          THEN CASE
                                                   WHEN SurveyOfferedAnswerID = 23
                                                   THEN CAST(10.00 AS FLOAT)
                                                   WHEN SurveyOfferedAnswerID = 24
                                                   THEN CAST((95.00 * 10.00) / 100.00 AS FLOAT)
                                                   ELSE 0
                                               END
                                          ELSE CASE
                                                   WHEN SurveyQuestionID IS NOT NULL
                                                        AND SurveyQuestionID = 11
                                                   THEN CASE
                                                            WHEN SurveyOfferedAnswerID = 26
                                                            THEN CAST(10.00 AS FLOAT)
                                                            WHEN SurveyOfferedAnswerID = 27
                                                            THEN CAST((95.00 * 10.00) / 100.00 AS FLOAT)
                                                            ELSE 0
                                                        END
                                                   ELSE 0
                                               END
                                      END
                                 ELSE 0
                             END
                  ),
                         ParentUserID
                  INTO #PFinalCandidateSatisfaction
                  FROM PCandidateSatisfactionDetails CSDT
                       LEFT JOIN PCandidateSatisfaction CS ON CSDT.CandidateID = CS.CandidateID
                       LEFT JOIN UserReportAuthority URA ON URA.UserID = CSDT.UserID;
             --Where CSDT.UserID = @UserID
             ----CANDIDATE SATISFACTION -----
             ---END-------
             -----ESCALATION-----
             -----START--------

             ;WITH PEscalationDetails
                  AS (
                  --OnBoarding Team Escalation must be 5%
                  SELECT TotalCount =
                  (
                      SELECT COUNT(1)
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE CAST(CCR.CreatedDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate
                  ),
                         MaxCount =
                  (
                      SELECT(CAST(COUNT(1) AS FLOAT) * 5.00) / 100.00 AS MaxCount
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE CAST(CCR.CreatedDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate
                  ),
                         OnBoardingTeamEscalation =
                  (
                      SELECT COUNT(1)
                      FROM CustomerComplainRegister CCR WITH (NOLOCK)
                      WHERE DepartmentID = 25
                            AND CAST(CCR.CreatedDate AS DATE) BETWEEN @PYearStartDate AND @PYearEndDate
                  ))
                  -- Department ID 25 -- OnBoarding Team
	   
	    
                  SELECT UM.UserID AS UserID,
                         URA.ParentUserID,
                         ParentEscalation =
                  (
                      SELECT CASE
                                 WHEN OnBoardingTeamEscalation > MaxCount
                                 THEN((OnBoardingTeamEscalation - MaxCount) * 0.1)
                                 ELSE 0.00
                             END
                      FROM PEscalationDetails
                  ),
                         MaxCount =
                  (
                      SELECT TOP 1 MaxCount
                      FROM PEscalationDetails
                  ),
                         OnBoardingTeamEscalation =
                  (
                      SELECT TOP 1 OnBoardingTeamEscalation
                      FROM PEscalationDetails
                  )
                  INTO #PEscalation
                  FROM UserMaster UM WITH (NOLOCK)
                       LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                       LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
                  WHERE UR.RoleID = 25
                        AND URA.ParentUserID = @UserID;
             ;WITH UserEscalation
                  AS (SELECT ROUND(CAST(COUNT(DISTINCT(CCR.CustomerComplainRegisterID)) AS FLOAT), 2) AS Complaintscounts,
                             UM.UserID
                      FROM OnBoardingExecutiveTxn OBE
                           LEFT JOIN OfferAcceptedMaster OAM ON OAM.OfferAcceptedID = OBE.OfferAcceptedID
                           LEFT JOIN OfferAcceptedTXN OAT ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN MultipleSelection MS ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           LEFT JOIN Selection S ON S.SelectionID = MS.SelectionID
                           LEFT JOIN RequirementMaster RM ON RM.RequirementID = S.RequirementID
                           LEFT JOIN ClientMaster CM ON CM.ClientID = RM.ClientID
                           LEFT JOIN CustomerComplainRegister CCR ON CCR.ClientID = CM.ClientID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON OBE.UserID = UM.UserID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
                      WHERE UR.RoleID = 25
                            AND CCR.ClientID IS NOT NULL
                            AND CCR.DepartmentID = 25
                      GROUP BY UM.UserID),
                  TotalOnBoarding
                  AS (SELECT ROUND(CAST(COUNT(1) AS FLOAT), 2) AS OnboardingCounts,
                             OBE.UserID
                      FROM OnBoardingStatusTxn OBS
                           LEFT JOIN OnBoardingExecutiveTxn OBE ON OBE.OfferAcceptedID = OBS.OfferAcceptedID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON OBE.UserID = UM.UserID
                           LEFT JOIN UserRoles UR WITH (NOLOCK) ON UR.UserID = UM.UserID
                      WHERE UR.RoleID = 25
                      GROUP BY OBE.UserID)
                  SELECT TOB.UserID,
                         (10 * ((ROUND(CAST(SUM(UEC.Complaintscounts) AS FLOAT), 2) * 100.00) / ROUND(CAST(SUM(TOB.OnboardingCounts) AS FLOAT), 2))) / 100 AS FinalEscalation
                  INTO #PFinalEscalation
                  FROM UserEscalation UEC WITH (NOLOCK)
                       LEFT JOIN TotalOnBoarding TOB WITH (NOLOCK) ON TOB.UserID = UEC.UserID
                  GROUP BY TOB.UserID; 

             ----------------------FINAL Query------------------

             INSERT INTO #PreYeartempCount
             (UserID,
              Username,
              Years,
              DaysToClear,
              AuditPass,
              CandidateSatisfaction,
              Escalation,
              TotalCount
             )
                    SELECT DTC.UserID,
                           UM.DisplayUserName,
                           Years = DATEPART(YEAR, @EndDate),
                           ISNULL(ROUND(CAST(AVG(DaysToClearPercentage) AS FLOAT), 2), 0) AS DaysToClear,
                           ISNULL(ROUND(CAST(AVG(AuditPass) AS FLOAT), 2), 0) AS AuditPass,
                           ISNULL(ROUND(CAST(AVG(SatisfactionPercentage) AS FLOAT), 2), 0) AS CandidateSatisfaction,
                           ISNULL(ROUND(CAST(AVG(FinalEscalation) AS FLOAT), 2), 0) AS Escalation,
                           COUNT(1) AS TotalCount
                    FROM UserMaster UM
                         INNER JOIN UserRoles UR ON UR.UserID = UM.UserID
                         INNER JOIN #PDaysToClear DTC ON DTC.UserID = UM.UserID
                         INNER JOIN #PFinalAuditOfDocuments FAD ON DTC.UserID = UM.UserID
                         INNER JOIN #PFinalCandidateSatisfaction FCS ON DTC.UserID = UM.UserID
                         INNER JOIN #PFinalEscalation FE ON DTC.UserID = UM.UserID
                    WHERE UR.RoleID = 25
                          AND UM.UserID = @UserID
                          AND @RoleID <> 5
                    GROUP BY DTC.UserID,
                             UM.DisplayUserName
                    UNION ALL
                    SELECT DTC.ParentUserID AS UserID,
                           UM.DisplayUserName,
                           Years = DATEPART(YEAR, @EndDate),
                           ISNULL(ROUND(CAST(AVG(DaysToClearPercentage) AS FLOAT), 2), 0) AS DaysToClear,
                           ISNULL(ROUND(CAST(AVG(AuditPass) AS FLOAT), 2), 0) AS AuditPass,
                           ISNULL(ROUND(CAST(AVG(SatisfactionPercentage) AS FLOAT), 2), 0) AS CandidateSatisfaction,
                           ISNULL(ROUND(CAST(AVG(ParentEscalation) AS FLOAT), 2), 0) AS Escalation,
                           COUNT(1) AS TotalCount
                    FROM UserMaster UM
                         INNER JOIN #PDaysToClear DTC ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #PFinalAuditOfDocuments FAD ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #PFinalCandidateSatisfaction FCS ON DTC.ParentUserID = UM.UserID
                         INNER JOIN #PEscalation ESC ON DTC.ParentUserID = UM.UserID
                    WHERE UM.UserID = @UserID
                          AND @RoleID = 5
                    GROUP BY DTC.ParentUserID,
                             UM.DisplayUserName;
				DECLARE @CurrentYearCount INT=0,@PYearCount INT=0
				SET @CurrentYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #CurrentYeartempCount) 
				SET @PYearCount = (SELECT ISNULL(Count(UserID),0) FROM  #PreYeartempCount)
				 
				IF(@CurrentYearCount = 0 AND @PYearCount > 0)
				    BEGIN
					 INSERT INTO #CurrentYeartempCount  (UserID, Username, Years,DaysToClear, AuditPass, CandidateSatisfaction,Escalation, TotalCount)
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID

				    END
				IF(@PYearCount = 0 AND @CurrentYearCount > 0)
				    BEGIN
					 INSERT INTO #PreYeartempCount  (UserID, Username, Years,DaysToClear, AuditPass, CandidateSatisfaction,Escalation, TotalCount)
					 SELECT @UserID,UM.DisplayUserName,DATEPART(YEAR,@EndDate),0,0,0,0,1
				      FROM UserMaster UM WITH (NOLOCK)
				      WHERE UM.UserID=@UserID
				    END

		   SELECT  DISTINCT UM.DisplayUserName,
                    CAST(T.UserID AS INT) as UserID,
                    CAST (ISNULL(T.DaysToClear, 0) AS decimal(5,2)) AS DaysToClear,
                    CAST(70 AS decimal(5,2)) AS GoalDaysToClear,
                    CAST ((ISNULL(T.DaysToClear, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalDaysToClear,
                    CAST(ISNULL(T.AuditPass, 0) AS decimal(5,2))AS AuditPass,
                    CAST(10 AS decimal(5,2)) AS GoalAuditPass,
                   CAST( ((ISNULL(T.AuditPass, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalAuditPass,
                    CAST(ISNULL(T.CandidateSatisfaction, 0) AS decimal(5,2)) AS CandidateSatisfaction,
                    CAST(10 AS decimal(5,2)) AS GoalCandidateSatisfaction,
                    CAST(((ISNULL(T.CandidateSatisfaction, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalCandidateSatisfaction,
                    CAST(ISNULL(T.Escalation, 0) AS decimal(5,2)) AS Escalation,
                   CAST( 10 AS decimal(5,2)) AS GoalEscalation,
                    CAST(((ISNULL(T.Escalation, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalEscalation,
                    CAST(ISNULL(T.TotalCount, 0) AS decimal(5,2)) as TotalCount,
                    CAST(DATEPART(Year,@EndDate) AS Varchar)AS Years,
                    CAST(@StartDate as datetime) KPIStartDate,
                    CAST(@EndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
             FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
                  LEFT JOIN #CurrentYeartempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID 

             UNION ALL

             SELECT DISTINCT UM.DisplayUserName,
		    CAST(T.UserID AS INT) as UserID,
                    CAST (ISNULL(T.DaysToClear, 0) AS decimal(5,2)) AS DaysToClear,
                    CAST(70 AS decimal(5,2)) AS GoalDaysToClear,
                    CAST ((ISNULL(T.DaysToClear, 0) * 100 / 70) AS decimal(5,2)) AS AchievementVsGoalDaysToClear,
                    CAST(ISNULL(T.AuditPass, 0) AS decimal(5,2))AS AuditPass,
                    CAST(10 AS decimal(5,2)) AS GoalAuditPass,
                   CAST( ((ISNULL(T.AuditPass, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalAuditPass,
                    CAST(ISNULL(T.CandidateSatisfaction, 0) AS decimal(5,2)) AS CandidateSatisfaction,
                    CAST(10 AS decimal(5,2)) AS GoalCandidateSatisfaction,
                    CAST(((ISNULL(T.CandidateSatisfaction, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalCandidateSatisfaction,
                    CAST(ISNULL(T.Escalation, 0) AS decimal(5,2)) AS Escalation,
                   CAST( 10 AS decimal(5,2)) AS GoalEscalation,
                    CAST(((ISNULL(T.Escalation, 0) * 100) / 10) AS decimal(5,2)) AS AchievementVsGoalEscalation,
                    CAST(ISNULL(T.TotalCount, 0) AS decimal(5,2)) as TotalCount,
                    CAST(DATEPART(Year,@PYearEndDate) AS Varchar)AS Years,
                    CAST(@PYearStartDate as datetime) KPIStartDate,
                   CAST( @PYearEndDate as datetime) KPIEndDate,
				@Kpitype as  KPITypeID,
				@ReportTypeID as  ReportTypeID
             FROM UserMaster UM WITH (NOLOCK)
                  LEFT JOIN UserRoles UR WITH (NOLOCK) ON UM.UserID = UR.UserID
                  LEFT JOIN UserReportAuthority URA WITH (NOLOCK) ON URA.UserID = UM.UserID
                  LEFT JOIN #PreYeartempCount T WITH (NOLOCK) ON T.UserID = UM.UserID
             WHERE T.UserID = @UserID





             --ON-BOARDING KPI----
             -----END-----
             DROP TABLE #DaysToClear;
             DROP TABLE #FinalAuditOfDocuments;
             DROP TABLE #FinalCandidateSatisfaction;
             DROP TABLE #FinalEscalation;
             DROP TABLE #Escalation;

		    DROP TABLE #PDaysToClear;
             DROP TABLE #PFinalAuditOfDocuments;
             DROP TABLE #PFinalCandidateSatisfaction;
             DROP TABLE #PFinalEscalation;
             DROP TABLE #PEscalation;

SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


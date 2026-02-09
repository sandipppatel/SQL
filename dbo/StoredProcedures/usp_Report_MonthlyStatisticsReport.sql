CREATE PROCEDURE [usp_Report_MonthlyStatisticsReport]

/*
Author	  : Drashti Patel 
Created By  : 19th Feb 2019
Description : MonthlyStatisticsReport
Parameters  : EXEC [dbo].[usp_Report_MonthlyStatisticsReport] 2018, 23
DECLARE
*/
@Year     INT = 2019,
@ClientID INT = 0
AS
     BEGIN
         BEGIN TRY
             DECLARE @StartDate DATETIME= '01/01/'+CONVERT(VARCHAR(5), @Year);
             DECLARE @EndDate DATETIME= '12/31/'+CONVERT(VARCHAR(5), @Year);--, @ClientNature VARCHAR(5)= '';

             IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #TRequirementIDs;
                 END;
             CREATE TABLE #TRequirementIDs
             (ID            INT IDENTITY(1, 1),
              RequirementID INT,
              [MonthName]   VARCHAR(15),
              MonthNumber   INT,
              [Year]        INT,
              StartDate     DATETIME,
              EndDate       DATETIME,
              InvoiceAmt    NUMERIC(18, 2)
             );
             CREATE CLUSTERED INDEX IX_TRequirementIDs_RequirementID ON #TRequirementIDs(RequirementId DESC);

             --INSERT INTO #TRequirementIDs([MonthName], MonthNumber, [Year], RequirementID)
             WITH CCC
                  AS (SELECT [MonthName] = CONVERT( VARCHAR(15), DATENAME(MONTH, DATEADD(MONTH, x.number, @StartDate))),
                             MONTH(DATEADD(MONTH, x.number, @StartDate)) AS MonthNumber,
                             YEAR(DATEADD(MONTH, x.number, @StartDate)) AS [Year],
                             x.number,
                             InvoiceAmt = 1 --(Select [dbo].[UDF_GetMonthlyInvoiceValue](CAST(DATEADD(MONTH, x.number, @StartDate) as DATETIME), CAST(DATEADD(Day,-1,DATEADD(MONTH, x.number + 1, @StartDate)) as DATETIME), @ClientIDList, NULL, NULL))			 
                      FROM master.dbo.spt_values x
                      WHERE x.type = 'P'
                            AND x.number <= DATEDIFF(MONTH, @StartDate, @EndDate))
                  INSERT INTO #TRequirementIDs
                  ([MonthName],
                   MonthNumber,
                   [Year],
                   RequirementID,
                   StartDate,
                   EndDate,
                   InvoiceAmt
                  )
                         SELECT [MonthName],
                                MonthNumber,
                                [Year],
                                xx.RequirementID,
                                CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATETIME),
                                CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATETIME),
                                ccc.InvoiceAmt
                         FROM CCC
                              CROSS APPLY
                         (
                             SELECT DISTINCT
                                    S.RequirementID
                             FROM Selection S WITH (NOLOCK)
                                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = ms.SelectionID
                                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                             WHERE MS.ActionTaken >= 2
                                   AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE) AND CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE)--DD
                             UNION
                             SELECT DISTINCT
                                    S.RequirementID
                             FROM MultipleSelection MS WITH (NOLOCK)
                                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                             WHERE SS.ActionID = 7
                                   AND Ms.actionTaken = 7
                                   AND OAM.HiringStatusID IN(2, 3)
                                  AND ((CAST(ISNULL(E.EmploymentStartDate, OAM.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE) AND CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE))--DD
                                       OR (CAST(OAM.ModifiedDate AS DATE) BETWEEN CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE) AND CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE)))--DD
                             UNION
                             SELECT DISTINCT
                                    S.RequirementID
                             FROM InterviewMaster IM WITH (NOLOCK)
                                  INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                             WHERE SS.ActionID >= 5
                                   AND MS.ActionTaken = 5
                                   AND SS.ActionID NOT IN(8, 9, 10)
                                  AND CAST(IM.InterviewDateTime AS DATE) BETWEEN CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE) AND CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE)--DD
                             UNION
                             SELECT DISTINCT
                                    S.RequirementID
                             FROM dbo.Selection AS S WITH (NOLOCK)
                                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                  LEFT OUTER JOIN
                             (
                                 SELECT EmploymentOATXNID,
                                        EmploymentExpectedEndDate AS EEDate,
                                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                 FROM EmploymentEnd WITH (NOLOCK)
                             ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                          AND enddate.destrank = 1
                             WHERE EPSD.EmploymentProjectStatusMasterID NOT IN(1)
                                  AND CAST(ISNULL(enddate.EEDate, E.ModifiedDate) AS DATE) BETWEEN CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE) AND CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE)--DD
                             UNION
                             SELECT DISTINCT
                                    S.RequirementID
                             FROM Selection S WITH (NOLOCK)
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                                  LEFT OUTER JOIN
                             (
                                 SELECT EmploymentOATXNID,
                                        EmploymentExpectedEndDate AS EEDate,
                                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                                 FROM EmploymentEnd
                             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                          AND enddate.destrank = 1
                             WHERE SS.ActionID = 7
                                   AND MS.ActionTaken = 7
                                   AND OAM.HiringStatusID = 2
                                   AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL
                                   AND (CONVERT(DATE, ISNULL(EmploymentStartDate, OfferAcceptedStartDate)) < CAST(DATEADD(Day, -1, DATEADD(MONTH, ccc.number + 1, @StartDate)) AS DATE)--DD
                                        AND CONVERT(DATE, ISNULL(enddate.EEDate, OAM.OfferAcceptedEndDate)) >= CAST(DATEADD(MONTH, ccc.number, @StartDate) AS DATE))--DD
                         ) xx;

				 
             --Select * from #TRequirementIDs
             --Select Count(1) from #TRequirementIDs T inner join RequirementMaster RM WITH(NOLOCK) on t.RequirementID = rm.RequirementID  where MonthNumber = 1
             --AND CHARINDEX(','+CAST(RM.ClientID AS VARCHAR(20))+',', REPLACE(','+'2'+',', ',,', '')) > 0



             IF OBJECT_ID('tempdb..#TempRequirementStatisticalSummary') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempRequirementStatisticalSummary;
                 END;
             CREATE TABLE #TempRequirementStatisticalSummary
             ([MonthName]   VARCHAR(20) NOT NULL,
              MonthNumber   INT NOT NULL,
              Year          INT NOT NULL,
              RequirementID INT NOT NULL,
              InvoiceAmt    NUMERIC(18, 2) NOT NULL,
              StartDate     DATETIME NOT NULL,
              EndDate       DATETIME NOT NULL,
              Submission    INT NOT NULL,
              Interview     INT NOT NULL,
              OfferAccepted INT NOT NULL,
              Hired         INT NOT NULL,
              NotHired      INT NOT NULL,
              Concluded     INT NOT NULL,
              HeadCount     INT NOT NULL
             );
             INSERT INTO #TempRequirementStatisticalSummary
             (MonthName,
              MonthNumber,
              Year,
              RequirementID,
              InvoiceAmt,
              StartDate,
              EndDate,
              Submission,
              Interview,
              OfferAccepted,
              Hired,
              NotHired,
              Concluded,
              HeadCount
             )
                    SELECT [MonthName] = CONVERT( VARCHAR(15), DATENAME(MONTH, DATEADD(MONTH, x1.number, @StartDate))),
                           MONTH(DATEADD(MONTH, x1.number, @StartDate)) AS MonthNumber,
                           YEAR(DATEADD(MONTH, x1.number, @StartDate)) AS [Year],
                           0 AS RequirementID,
                           InvoiceAmt = 1.0,
                           CAST(DATEADD(MONTH, x1.number, @StartDate) AS        DATE),
                           CAST(DATEADD(Day, -1, DATEADD(MONTH, x1.number + 1, @StartDate)) AS        DATE),
                           0,
                           0,
                           0,
                           0,
                           0,
                           0,
                           0
                    FROM master.dbo.spt_values x1
                    WHERE x1.type = 'P'
                          AND x1.number <= DATEDIFF(MONTH, @StartDate, @EndDate)
                    UNION ALL
                    SELECT [MonthName],
                           MonthNumber,
                           [Year],
                           RM.RequirementID,
                           InvoiceAmt,
                           tm.StartDate,
                           tm.EndDate,
                           Submission =
                    (
                        SELECT COUNT(0)
                        FROM MultipleSelection AS MS WITH (NOLOCK)
                             INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                             INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                             INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                        WHERE MS.ActionTaken = 3
                              AND SM.SubmissionStatus = 2
                              AND SS.ActionID >= 3
                              --AND SS.ActionID NOT IN(8, 10) --Commented by Drashti on 20/02/2019
                              AND CAST(MS.ActionTakenDate AS      DATE) BETWEEN CAST(ISNULL(TM.StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(TM.EndDate, MS.ActionTakenDate) AS DATE)--DD
                              AND S.RequirementID = TM.RequirementID
                    ),
                           Interview =
                    (
                        SELECT COUNT(0)
                        FROM InterviewMaster IM WITH (NOLOCK)
                             INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                             INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                             INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                             INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                        WHERE SS.ActionID >= 5
                              AND MS.ActionTaken = 5
                              AND SS.ActionID NOT IN(8, 9, 10)
                             AND CAST(IM.InterviewDateTime AS       DATE) BETWEEN CAST(ISNULL(TM.StartDate, IM.InterviewDateTime) AS DATE) AND CAST(ISNULL(TM.EndDate, IM.InterviewDateTime) AS DATE)--edited by Drashti on 20/02/2019
                             AND S.RequirementID = TM.RequirementID
                    ),
                           [OfferAccepted] =
                    (
                        SELECT COUNT(S.SelectionID)
                        FROM dbo.Selection AS S WITH (NOLOCK)
                             INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                             INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                             INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                        WHERE SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1 --Edited by Drashti on 20/02/2019
                              AND CAST(OAM.CreatedDate AS DATE) BETWEEN CAST(ISNULL(TM.StartDate, OAM.CreatedDate) AS DATE) AND CAST(ISNULL(TM.EndDate, OAM.CreatedDate) AS DATE)--Edited by Drashti on 20/02/2019
                              AND S.RequirementID = RM.RequirementID
                    ),
                           [Hired] =
                    (
                        SELECT COUNT(S.SelectionID)
                        FROM dbo.Selection AS S WITH (NOLOCK)
                             INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                             INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                             INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                             INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                             LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                             LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                        WHERE SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 2
                              AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS         DATE) BETWEEN CAST(ISNULL(TM.StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(TM.EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)--Edited by Drashti on 20/02/2019
                              AND S.RequirementID = RM.RequirementID
                    ),
                           [NotHired] =
                    (
                        SELECT COUNT(S.SelectionID)
                        FROM dbo.Selection AS S WITH (NOLOCK)
                             INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                             INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                             INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                        WHERE SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 3
                              AND (CAST(ISNULL(oam.ModifiedDate, oam.CreatedDate) AS      DATE) BETWEEN CAST(ISNULL(TM.StartDate, ISNULL(oam.ModifiedDate, oam.CreatedDate)) AS DATE) AND CAST(ISNULL(TM.EndDate, ISNULL(oam.ModifiedDate, oam.CreatedDate)) AS DATE))--Edited by Drashti on 20/02/2019
                              AND S.RequirementID = RM.RequirementID
                    ),
                           [Concluded] =
                    (
                        SELECT COUNT(S.SelectionID)
                        FROM dbo.Selection AS S WITH (NOLOCK)
                             INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                             INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                             INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                             INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                             LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                             LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                             LEFT OUTER JOIN
                        (
                            SELECT EmploymentOATXNID,
                                   EmploymentExpectedEndDate AS EEDate,
                                   ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd WITH (NOLOCK)
                        ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                                     AND enddate.destrank = 1
                        WHERE --EPSD.EmploymentProjectStatusMasterID NOT IN(1)  --Commented by Drashti on 20/02/2019
                        --AND CAST(ISNULL(enddate.EEDate, E.ModifiedDate) AS     DATE) BETWEEN CAST(TM.StartDate AS DATE) AND CAST(TM.EndDate AS DATE) --Commented by Drashti on 20/02/2019
                        S.RequirementID = TM.RequirementID
                        AND SS.ActionID = 7 --Added by Drashti on 20/02/2019
                        AND Ms.actionTaken = 7 --Added by Drashti on 20/02/2019
                        AND EPSD.EmploymentProjectStatusMasterID NOT IN(1, 10, 11) --Added by Drashti on 20/02/2019
                             AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS     DATE) BETWEEN CAST(TM.StartDate AS DATE) AND CAST(TM.EndDate AS DATE) --Added by Drashti on 20/02/2019
                    ),
                           HeadCount =
                    (
                        SELECT COUNT(1)
                        FROM Selection S WITH (NOLOCK)
                             INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                             INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                             LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                             LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                             LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                             LEFT OUTER JOIN
                        (
                            SELECT EmploymentOATXNID,
                                   EmploymentExpectedEndDate AS EEDate,
                                   ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                            FROM EmploymentEnd
                        ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                     AND enddate.destrank = 1
                        WHERE SS.ActionID = 7
                              AND MS.ActionTaken = 7
                              AND OAM.HiringStatusID = 2
                              AND EPSD.EmploymentProjectStatusMasterID IS NOT NULL
                              AND (CONVERT(       DATE, EmploymentStartDate) <= CONVERT(DATE, TM.EndDate) --Edited by Drashti on 20/02/2019
                                   AND CONVERT(DATE, enddate.EEDate) >= CONVERT(DATE, TM.StartDate)) --Edited by Drashti on 20/02/2019
                              AND S.RequirementID = TM.RequirementID
                    )
                    -- INTO #TempRequirementStatisticalSummary
                    FROM #TRequirementIDs TM
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON tm.RequirementID = RM.RequirementID
                         LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                         LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
                         LEFT JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID --Added by Nehal 11042016
                         LEFT JOIN PayRateTypeMaster PRM WITH (NOLOCK) ON RR.PayRateTypeID = PRM.PayRateTypeID --Added by Nehal 11042016
                         LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
                         LEFT OUTER JOIN UserMaster UTL WITH (NOLOCK) ON UTL.UserID = rmTxn.TeamLead
                         LEFT OUTER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                         LEFT OUTER JOIN CategoryMaster CCM WITH (NOLOCK) ON CCM.CategoryID = RM.CategoryID
                         LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                         LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID --LEFT OUTER JOIN RequirementDates RD WITH(NOLOCK) ON Rm.RequirementID = Rd.RequirementID
                         LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                         LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CM.ClientAccountTypeID = CAT.ClientAccountTypeID
                         LEFT JOIN RequirementLocation rl ON rl.RequirementID = RM.RequirementID
                         LEFT JOIN AddressMaster ram ON ram.AddressID = rl.AddressID
                         LEFT JOIN ZIPCodeMaster rzm ON rzm.ZIPCodeID = ram.ZIPCodeID
                         LEFT JOIN CityMaster rcm ON rcm.CityID = rzm.CityID
                         LEFT JOIN StateMaster stateMst ON rcm.StateID = stateMst.StateID
                         LEFT JOIN RequirementSubClientTxn RSCT WITH (NOLOCK) ON RSCT.RequirementID = RM.RequirementID --Added by Drashti on 18th Jan 2018 for SubClient Filter
                         LEFT JOIN SubClient SC WITH (NOLOCk) ON SC.SubClientID = RSCT.SubClientID
                                                                 AND sc.ClientID = cm.ClientID--Added by Drashti on 18th Jan 2018 for SubClient Filter
                    WHERE RM.ClientID = @ClientID
                    ORDER BY [Year],
                             MonthNumber;
             DECLARE @CName VARCHAR(255)=
             (
                 SELECT ClientName
                 FROM ClientMaster WITH (NOLOCK)
                 WHERE ClientID = @ClientID
             );
             IF OBJECT_ID('tempdb..#RequirementStatisticalSummary') IS NOT NULL
                 BEGIN
                     DROP TABLE #RequirementStatisticalSummary;
                 END;
             WITH CC
                  AS (SELECT CONVERT( VARCHAR(10), CONVERT(CHAR(3), [MonthName])) Duration, --CONCAT(CONVERT(CHAR(3), [MonthName]), '', LTRIM(STR([YEAR])))) Duration,
                             CAST(SUM(CASE
                                          WHEN Submission > 0
                                          THEN 1
                                          ELSE 0
                                      END) AS    NUMERIC(18, 2)) AS [10-TotalRequirement],
                             CAST(SUM(Submission) AS    NUMERIC(18, 2)) [20-Submission],
                             CAST(SUM(Interview) AS    NUMERIC(18, 2)) [30-Interview],
                             CAST(SUM(OfferAccepted) AS    NUMERIC(18, 2)) [40-OfferAccepted],
                             CAST(SUM(Hired) AS    NUMERIC(18, 2)) [60-Hired],
                             CAST(SUM(NotHired) AS    NUMERIC(18, 2)) [50-NotHired],
                             CAST(SUM(Concluded) AS    NUMERIC(18, 2)) [70-Concluded],
                             CAST(SUM(HeadCount) AS    NUMERIC(18, 2)) [80-HeadCount],
                             CAST(
                                 (
                                     ISNULL((SELECT SUM(TotalNetAmount)
                                     FROM InvoiceMaster IM WITH (NOLOCK)
                                          INNER JOIN FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = IM.ClientID
                                          INNER JOIN FinanceSourceProsClientMapping FSCM WITH (NOLOCK) ON FSCM.FinanceClientID = FCM.FinanceClientID
                                          INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = FSCM.ClientID
                                     WHERE CM.ClientID = @ClientID
                                           AND CAST(IM.InvoiceDate AS    DATE) BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE)
                                     GROUP BY CM.ClientID),0)
                                 ) AS NUMERIC(18, 2)) [90-InvoiceAmt], --Added By Shailesh Desai

					   CAST(
                                 (
                                     SELECT [dbo].[UDF_Get_HoursBy_ProjectAndUser](StartDate, EndDate, 1, @CName, '-NA-')
                                 ) AS    VARCHAR(25)) AS [92-TotalHours], 

                                 --CAST('1' AS    NUMERIC(18, 2)) [90-InvoiceAmt],
                             --CAST('1' AS    NUMERIC(18, 2)) [92-TotalHours],
                             [MonthNumber],
                             [YEAR]
                      FROM #TempRequirementStatisticalSummary
                      GROUP BY [MonthName],
                               [YEAR],
                               [MonthNumber],
                               [InvoiceAmt],
                               StartDate,
                               EndDate)
                  SELECT Duration,
                         [10-TotalRequirement],
                         [20-Submission],
                         [30-Interview],
                         [40-OfferAccepted],
                         [60-Hired],
                         [50-NotHired],
                         [70-Concluded],
                         [80-HeadCount],
                         [90-InvoiceAmt],
                         [MonthNumber],
                         [YEAR],
                         --[91-AmtInUSD] = 0, --CAST(([90-InvoiceAmt] /1) AS NUMERIC(18, 2)),
                         REPLACE(LEFT([92-TotalHours], CHARINDEX('/', [92-TotalHours])-1), ':', '.') AS [92-TotalHours],
                         RIGHT([92-TotalHours], LEN([92-TotalHours])-CHARINDEX('/', [92-TotalHours])) AS [93-TotalUsers]
                  INTO #RequirementStatisticalSummary
                  FROM CC
                  ORDER BY [YEAR],
                           [MonthNumber];


             INSERT INTO #RequirementStatisticalSummary
                    SELECT 'YearSum' AS Duration,
                           SUM([10-TotalRequirement]) AS [10-TotalRequirement],
                           SUM([20-Submission]) AS [20-Submission],
                           SUM([30-Interview]) AS [30-Interview],
                           SUM([40-OfferAccepted]) AS [40-OfferAccepted],
                           SUM([60-Hired]) AS [60-Hired],
                           SUM([50-NotHired]) AS [50-NotHired],
                           SUM([70-Concluded]) AS [70-Concluded],
                           SUM([80-HeadCount]) AS [80-HeadCount],
                           SUM([90-InvoiceAmt]) AS [90-InvoiceAmt],
                          13 AS MonthNumber,
					 MAX(YEAR) as YEAR,
                           --SUM([91-AmtInUSD]) AS [91-AmtInUSD],
                           '0.00' AS [92-TotalHours],
                           '0.00' AS [93-TotalUsers]
                    FROM #RequirementStatisticalSummary;


             IF OBJECT_ID('tempdb..#RSSummary') IS NOT NULL
                 BEGIN
                     DROP TABLE #RSSummary;
                 END;
             SELECT Duration,
                    CAST([10-TotalRequirement] AS NUMERIC(18, 2)) AS [10-TotalRequirement],
                    CAST([20-Submission] AS NUMERIC(18, 2)) AS [20-Submission],
                    CAST([30-Interview] AS NUMERIC(18, 2)) AS [30-Interview],
                    CAST([40-OfferAccepted] AS NUMERIC(18, 2)) AS [40-OfferAccepted],
                    CAST([60-Hired] AS NUMERIC(18, 2)) AS [60-Hired],
                    CAST([50-NotHired] AS NUMERIC(18, 2)) AS [50-NotHired],
                    CAST([70-Concluded] AS NUMERIC(18, 2)) AS [70-Concluded],
                    CAST([80-HeadCount] AS NUMERIC(18, 2)) AS [80-HeadCount],
                    CAST([90-InvoiceAmt] AS NUMERIC(18, 2)) AS [90-InvoiceAmt],
                    MonthNumber,
                    YEAR,
                    --CAST([91-AmtInUSD] AS NUMERIC(18, 2)) AS [91-AmtInUSD],
                    CAST([92-TotalHours] AS NUMERIC(18, 2)) AS [92-TotalHours],
                    CAST([93-TotalUsers] AS NUMERIC(18, 2)) AS [93-TotalUsers]
             INTO #RSSummary
             FROM #RequirementStatisticalSummary;
             DECLARE @S VARCHAR(4000)= '', @IsnullCols VARCHAR(2000)= '', @Cols VARCHAR(3000)= '';
             SELECT @Cols = STUFF(
                                 (
                                     SELECT ','+Duration
                                     FROM #RSSummary
                                     ORDER BY [YEAR],
                                              [MonthNumber]
                                     FOR XML PATH('')
                                 ), 1, 1, ''),
                    @IsnullCols = STUFF(
                                       (
                                           SELECT ',ISNULL('+Duration+',''0'') as '+Duration
                                           FROM #RSSummary
                                           ORDER BY [YEAR],
                                                    [MonthNumber]
                                           FOR XML PATH('')
                                       ), 1, 1, '');
             SET @S = 'SELECT [Action],'+@IsnullCols+'
FROM ( 
	   SELECT Duration , [Action], Convert(NUMERIC(18, 2), Val) Val
    FROM  #RSSummary AS t1
    UNPIVOT
    (
	   Val  FOR [Action] IN ([93-TotalUsers],[92-TotalHours],[10-TotalRequirement], [20-Submission], [30-Interview], [40-OfferAccepted], [60-Hired], [50-NotHired], [70-Concluded], [80-HeadCount], [90-InvoiceAmt]  )
    ) AS unpvt  
) AS t2
PIVOT
(
 max(Val) FOR Duration IN ('+@Cols+'
)
) AS pvt Order by [Action]
';
             EXEC (@S);
             --Select @S
             --SELECT 'MSP' AS ClientNature;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


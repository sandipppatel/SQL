CREATE PROCEDURE [Usp_Service_OverallPerformanceSummary_Body]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 28-11-2017
-- Description	: Summary of Overall Performance Report for email body
-- EXEC Usp_Service_OverallPerformanceSummary_Body '2020-03-05','2020-03-05'

--Update By : SWETA RANA
--Updated Date : 9-3-2020
-- Remove top ten submission and Top ten Requirement Table 
-- Added Performancy Summary 
--i.	This table should reflect only top new 15, recently added requirements.
--ii.	New Requirement column reflects the recently added requirements only .
--iii.	Total Requirement column reflects the number of total requirement present against the particular client. 
--iv.	New Submission column reflects the number of submission made against the new requirement on each day. (It should not contain earlier days data) 
--v.	Total Submission column reflects the number of total submission made against the total Requirement.
--vi.	Total Position column reflects the number of total position opened against the total requirement. 
--vii.	Total Slot column reflects the number of total slots available against the total requirement. 

--New Client Summary
--i.	This table should contain maximum 10 row not more than that. 
--ii.	This table should contain last 90 days data.
--1.	EXAMPLE 1:
--  a.	 If new created clients in last 90 days are 15 , than this table should reflect only 10 clients which are most recently created. 
--2.	EXAMPLE 2: 
--  a.	If new created clients in last 90 days are only 3, than this table should reflect 3 rows only. 

--Client Type - 3 OnBoarded

-- =============================================
@StartDate DATETIME = NULL, --'2016-12-27 00:00:00.000'
@EndDate   DATETIME = NULL --'2017-1-2 00:00:00.000'
AS
     BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;
		   	DECLARE @ClientTypeOnBoard INT=3
             IF @StartDate IS NULL
                 BEGIN
                     SET @StartDate = DATEADD(DD, -1, GETDATE());
                 END;
             IF @EndDate IS NULL
                 BEGIN
                     SET @EndDate = GETDATE();
                 END;
             DECLARE @daydiff INT= DATEDIFF(day, @StartDate, @EndDate);
             --set @StartDate='09/26/2017'
             --set @EndDate='09/26/2017'

             --mail body total submission
             DECLARE @ReqMessage VARCHAR(500)= 'Received #TotalRequirement# new Requirements #TotalAnswered# have been answered - #SubmissionPercentage#% same day participation.';
             DECLARE @SubMessage VARCHAR(500)= 'Total #TotalSubmission# submissions, #PRSubmission# submissions were made within 24 hours - #SummaryPercentage#% turnaround ratio. ( Target 80%)';
             DECLARE @PipeLineCandidate VARCHAR(500)= '#TotalCount# New candidates added into the system across Pipeline requirements today.';
             IF @daydiff > 1
                 BEGIN
                     SET @ReqMessage = '';
                     SET @SubMessage = '';
                 END;
             WITH TTable
                  AS (
                  SELECT 1 SNo,
                         @ReqMessage AS msg
                  UNION ALL
                  SELECT 2 SNo,
                         @ReqMessage AS msg
                  UNION ALL
                  SELECT 3 SNo,
                         @ReqMessage AS msg)
                  SELECT ISNULL(a.Messsage, TTable.msg) AS Messsage
                  FROM TTable
                       LEFT JOIN
                  (
                      SELECT TOP 1 1 AS SNO,
                                   Messsage = REPLACE(REPLACE(REPLACE(@ReqMessage, '#TotalRequirement#', COUNT(0)), '#TotalAnswered#', (COUNT(0)-SUM(CASE
                                                                                                                                                         WHEN Submission = 0
                                                                                                                                                         THEN 1
                                                                                                                                                         ELSE 0
                                                                                                                                                     END))), '#SubmissionPercentage#', (((COUNT(0)-SUM(CASE
                                                                                                                                                                                                           WHEN Submission = 0
                                                                                                                                                                                                           THEN 1
                                                                                                                                                                                                           ELSE 0
                                                                                                                                                                                                       END))*100)/COUNT(0)))
                    
                      FROM TempRequirementPerformance
                      WHERE CAST(CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)		
                      GROUP BY CAST(CreatedDate AS DATE)
                      UNION ALL
                      SELECT 2 AS SNo,
                             Messsage = REPLACE(REPLACE(REPLACE(@SubMessage, '#TotalSubmission#', SUM(OPSubmission)), '#PRSubmission#', SUM(PRSubmission)), '#SummaryPercentage#', ((SUM(PRSubmission)*100)/SUM(OPSubmission)))
                      FROM TempRequirementPerformanceSummary
                      UNION ALL
                      SELECT 3 AS SNo,
                             Messsage = REPLACE(@PipeLineCandidate, '#TotalCount#', LTRIM(RTRIM(STR(COUNT(0)))))
                      FROM CandidateFlag
                      WHERE FlagID = 18
                            AND CAST(CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                  ) A ON A.SNO = TTable.SNo;

		   --Sweta Rana -- 9-3-2020
             --PERFORMANCE SUMMARY
             IF OBJECT_ID('tempdb..#TempRequirementList') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempRequirementList;
                 END;

		  CREATE TABLE #TempRequirementList(
					   ClientName varchar(100),
					   NewRequirement INT,
					   TotalRequirement INT,
					   NewSubmission INT,
					   TotalSubmission INT,
					   TotalPosition INT,
					   TotalSlot INT,
					   ClientID INT)



		    IF OBJECT_ID('tempdb..#TempClientList') IS NOT NULL
                 BEGIN
                     DROP TABLE #TempClientList;
                 END;

		  CREATE TABLE #TempClientList(
					   ClientName varchar(100),
					   ClientCreatedDate Datetime,
					   TotalRequirement INT,
					   TotalSubmisison INT,
					   TotalPositionOpen INT,
					   TotalSlot INT,
					   ClientID INT)
					    
             ;WITH NewRequirements
                  AS (SELECT TOP 15 COUNT(RM.RequirementID) AS NewRequirementCount,
                                    RM.ClientID,
                                    CM.ClientName
                                    --CAST(RM.CreatedDate AS DATE) AS CreatedDate
                      FROM RequirementMaster RM
                           INNER JOIN ClientMaster CM ON RM.ClientID = CM.ClientID
                           INNER JOIN RequirementStatusTxn RST ON RM.RequirementID = RST.RequirementID
                      WHERE CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                            AND RM.ClientID <> 110
                            AND RST.StatusID = 1
					   AND CM.ClientTypeID=@ClientTypeOnBoard
                      GROUP BY RM.ClientID,
                               --CAST(RM.CreatedDate AS DATE),
                               CM.ClientName
                      ORDER BY NewRequirementCount DESC),
                  TotalRequirements
                  AS (SELECT NR.ClientID AS ClientID,
                             COUNT(RM.RequirementID) AS TotalRequirement
                      FROM NewRequirements NR
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON NR.ClientID = RM.ClientID
                           INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                      WHERE RST.StatusID = 1
                      GROUP BY NR.ClientID),
                  SubmissionCountList
                  AS (SELECT RM.ClientID,
                             COUNT(0) AS Submissioncount
                      FROM RequirementMaster RM WITH (NOLOCK)
                           LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                           LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                           LEFT JOIN SingleSelection AS SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           LEFT JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           LEFT JOIN SubmissionTXN AS ST WITH (NOLOCK) ON MS.MultipleSelectionID = ST.MultipleSelectionID
                           LEFT JOIN SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID
                      WHERE RM.ClientID <> 110
                            AND RST.StatusID = 1
                            AND MS.ActionTaken = 3
                            AND SM.SubmissionStatus = 2
                            AND SS.ActionID >= 3
					   AND CM.ClientTypeID=@ClientTypeOnBoard -- OnBoarded
                            AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)
					   AND CAST(RM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                      GROUP BY RM.ClientID),
                  NewSubmissionCountList
                  AS (SELECT NR.ClientID,
                             ISNULL(Submissioncount, 0) AS NewSubmissioncounts
                      FROM NewRequirements NR
                           LEFT JOIN SubmissionCountList SCL WITH (NOLOCK) ON NR.ClientID = SCL.ClientID),
                  TotalSubmissionCountList
                  AS (SELECT RM.ClientID,
                             COUNT(0) AS TotalSubmissioncount
                      FROM RequirementMaster RM WITH (NOLOCK)
                           LEFT JOIN ClientMaster CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                           LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                           LEFT JOIN SingleSelection AS SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           LEFT JOIN MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           LEFT JOIN SubmissionTXN AS ST WITH (NOLOCK) ON MS.MultipleSelectionID = ST.MultipleSelectionID
                           LEFT JOIN SubmissionMaster AS SM WITH (NOLOCK) ON ST.SubmissionID = SM.SubmissionID
                           LEFT JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID = UM.UserID
                      WHERE RM.ClientID <> 110
                            AND RST.StatusID = 1
                            AND MS.ActionTaken = 3
                            AND SM.SubmissionStatus = 2
                            AND SS.ActionID >= 3
					   AND CM.ClientTypeID=@ClientTypeOnBoard
                      GROUP BY RM.ClientID),
                  TotalPositionOpenedList
                  AS (SELECT RM.ClientID,
                             SUM(PositionsOpened) AS TotalPS,
                             SUM(RM.Slots) AS TotalSlots
                      FROM RequirementMaster RM WITH (NOLOCK)
                           LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                      WHERE RST.StatusID = 1
                      GROUP BY ClientID)

			 INSERT INTO  #TempRequirementList
                  SELECT 
                         NR.ClientName,
                         ISNULL(NewRequirementCount, 0),
                         ISNULL(TR.TotalRequirement, 0),
                         ISNULL(NewSubmissioncounts, 0),
                         ISNULL(TotalSubmissioncount, 0),
                         ISNULL(TotalPS, 0),
                         ISNULL(TotalSlots, 0),
					NR.ClientID
                  
                  FROM NewRequirements NR
                       LEFT JOIN TotalRequirements TR WITH (NOLOCK) ON NR.ClientID = TR.ClientID
                       LEFT JOIN NewSubmissionCountList NSCL WITH (NOLOCK) ON NR.ClientID = NSCL.ClientID
                       LEFT JOIN TotalSubmissionCountList TSCL WITH (NOLOCK) ON NR.ClientID = TSCL.ClientID
                       LEFT JOIN TotalPositionOpenedList TPOL WITH (NOLOCK) ON NR.ClientID = TPOL.ClientID;


			 IF (SELECT COUNT(*) FROM #TempRequirementList) = 0
			 BEGIN 
				INSERT INTO #TempRequirementList
				SELECT 
					  'No Client',0,0,0,0,0,0,0
					  
				END

			 SELECT * FROM #TempRequirementList

             --NEW CLIENT SUMMARY
          ;WITH  NewClientList AS( SELECT TOP 10 ClientName,
                           CAST(CM.CreatedDate AS  DATE) AS ClientCreatedDate,
                           TotalRequirement =
             (
                 SELECT ISNULL(COUNT(0), 0)
                 FROM TempRequirementPerformance TR WITH (NOLOCK)
                 WHERE TR.ClientName = CM.ClientName
                       AND CAST(TR.CreatedDate AS  DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
             ),
                           TotalSubmisison =
             (
                 SELECT ISNULL(SUM(Submission), 0)
                 FROM TempRequirementPerformance TR WITH (NOLOCK)
                 WHERE TR.ClientName = CM.ClientName
                       AND CAST(TR.CreatedDate AS   DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
             ),
                           TotalPositionOpen =
             (
                 SELECT ISNULL(SUM(PositionsOpened), 0)
                 FROM TempRequirementPerformance TR WITH (NOLOCK)
                 WHERE TR.ClientName = CM.ClientName
                       AND CAST(TR.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
             ),
                           TotalSlot =
             (
                 SELECT ISNULL(SUM(Slots), 0)
                 FROM TempRequirementPerformance TR WITH (NOLOCK)
                 WHERE TR.ClientName = CM.ClientName
                       AND CAST(TR.CreatedDate AS         DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
             ),
		   CM.ClientID
             FROM ClientMaster CM WITH (NOLOCK)
             WHERE CreatedDate > DATEADD(MONTH, -3, GETDATE())
                   AND IsActive = 1
             ORDER BY CreatedDate DESC)

			 INSERT INTO  #TempClientList
                  SELECT 
                         NC.ClientName,
					NC.ClientCreatedDate,
                         ISNULL(NC.TotalRequirement, 0),
                         ISNULL(NC.TotalSubmisison, 0),
                         ISNULL(NC.TotalPositionOpen, 0),
                         ISNULL(NC.TotalSlot, 0),
					NC.ClientID
				    FROM NewClientList NC WITH(NOLOCK)

			  IF (SELECT COUNT(*) FROM #TempClientList) = 0
			 BEGIN 
				INSERT INTO #TempClientList
				SELECT 
					  'No Client',GETDATE(),0,0,0,0,0					  
				END

				SELECT * from #TempClientList

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF(@@ERROR <> 0)
                 BEGIN
                     EXEC uspErrorHandling;
                 END;
         END CATCH;
     END;

GO


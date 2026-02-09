
CREATE PROCEDURE [Beta_usp_Report_RequirementDailyStatusUpdate] 
-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 07-May-2020
	-- Description	:  Requirement Daily Status Update
	-- EXEC Beta_usp_Report_RequirementDailyStatusUpdate 1,500,'05/03/2020','05/09/2020',1
-- =============================================
@PageNo INT = 1
,@PageSize INT = 20	
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 20

		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 
		
		
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;

			IF OBJECT_ID('tempdb..#TResult') IS NOT NULL
                 BEGIN
                     DROP TABLE #TResult;
                 END;
             CREATE TABLE #TResult
             (RequirementID   INT,              
              Submission      INT,              
              Interview       INT,             
              Hired           INT,              
              Rejected        INT,
              Withdraw        INT
              
             );
             INSERT INTO #TResult
             (RequirementID,              
              Submission,              
              Interview,              
              Hired,              
              Rejected,
              Withdraw
             )

			 SELECT S.RequirementID,                          
                           SUM(CASE
                                   WHEN Ms.ActionTaken = 3
                                        AND SS.ActionID >= 3
                                        AND SM.SubmissionStatus = 2
                                   THEN 1
                                   ELSE 0
                               END) AS Submission,
                           
                           SUM(CASE
                                   WHEN SS.ActionID >= 5
                                        AND MS.ActionTaken = 5
                                        AND SS.ActionID NOT IN(8, 9, 10)
                    AND CAST(IM.InterviewDateTime AS DATE) = CAST(RDS.CreateDate AS DATE)
                                   THEN 1
                                   ELSE 0
                               END) AS Interview,                           
                           SUM(CASE
                                   WHEN SS.ActionID = 7
                                        AND Ms.actionTaken = 7
                                        AND OAM.HiringStatusID = 2
                                        AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) = CAST(RDS.CreateDate AS DATE)
                                   THEN 1
                                   ELSE 0
                               END) AS [Hired],
                           
                           SUM(CASE
                                   WHEN SS.ActionID >= 9
                                        AND MS.ActionTaken = 9
                                   THEN 1
                                   ELSE 0
                               END) AS Rejected,
                           SUM(CASE
                                   WHEN SS.ActionID >= 10
                                        AND MS.ActionTaken = 10
                                   THEN 1
                                   ELSE 0
                               END) AS Withdraw                           
                    FROM dbo.Selection AS S WITH (NOLOCK)
                         INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                         INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                         LEFT JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                         LEFT JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                         LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                         LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                         LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
                         LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                         LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                         LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                         LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						 LEFT JOIN RequirementDailyStatusUpdate RDS WITH(NOLOCK) ON RDS.RequirementID = S.RequirementID
                    WHERE((CAST(MS.ActionTakenDate AS DATE) = CAST(RDS.CreateDate AS DATE))
                          OR (SS.ActionID = 7
                              AND Ms.actionTaken = 7
                              AND OAM.HiringStatusID = 1
                              AND CAST(OAM.CreatedDate AS DATE) = CAST( RDS.CreateDate AS DATE))
                          OR (SS.ActionID >= 5
                              AND MS.ActionTaken = 5
                              AND SS.ActionID NOT IN(8, 9, 10)
                    AND CAST(IM.InterviewDateTime AS DATE) = CAST( RDS.CreateDate AS DATE))
                         OR (SS.ActionID = 7
                             AND Ms.actionTaken = 7
                             AND OAM.HiringStatusID = 2
                             AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)= CAST( RDS.CreateDate AS DATE)))
					AND CAST( RDS.CreateDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                    GROUP BY S.RequirementID;
		
		
		SELECT RM.RequirementCode
				,RM.RequirementID
				,RDS.TLRemarks
				,RDS.QueFirst
				,RDS.QueSec
				,RDS.QueThird
				,UM.DisplayUserName AS UserName
				,RDS.CreateDate AS CreatedDate
				,Submission,              
              Interview,              
              Hired,              
              Rejected,
              Withdraw,
			  RR.BillRateFromClient,
			  RM.CreatedDate AS RequirementCreateDate,
			  RM.ModifiedDate,
			  RM.DueDate,
              RR.PayRateToCandidate,
			COUNT(1) over() as TotalCount 
			FROM RequirementDailyStatusUpdate RDS 
			LEFT JOIN #TResult TM WITH(NOLOCK) ON RDS.RequirementID = TM.RequirementID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RDS.RequirementID
			INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RDS.CreatedBy			
            INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID		
		WHERE CAST(RDS.CreateDate AS DATE) BETWEEN  CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)

			
		--Offset @firstRecord rows
		--Fetch Next @pageSize rows only OPTION (RECOMPILE);
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		IF (@@ERROR <> 0)
			Rollback transaction
		EXEC uspErrorHandling
	END CATCH;
END

GO


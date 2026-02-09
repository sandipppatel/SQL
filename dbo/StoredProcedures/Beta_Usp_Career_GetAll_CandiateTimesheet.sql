

CREATE PROCEDURE [Beta_Usp_Career_GetAll_CandiateTimesheet]
/*
	Author		:	Shailesh Desai
	Created date:	27-07-2020
	Description :	Get All Candidate Timesheet.......
 	Parameters	:	Exec [Usp_GetAll_CandiateTimesheet] 11
*/
	@PageNo INT=1,
	@PageSize INT=0,	
	@EmploymentID INT = 2927,
	@StartDate DateTime = '07/01/2020',
	@EndDate DateTime = '07/25/2020',
	@Statusid INT = 0
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
		DECLARE @StartWeekno INT= 0;
        DECLARE @EndWeekno INT= 0;

		SET @StartWeekno = DATEPART(WK, @StartDate);
		SET @EndWeekno = DATEPART(WK, @EndDate);

		IF @StartDate = NULL	
				BEGIN
					SET @StartDate = DATEADD(d,7,GETDATE())
				END 

			IF @EndDate = NULL	
				BEGIN
					SET @EndDate = GETDATE()
				END 

				SET @StartWeekno = DATEPART(WK, @StartDate);
				SET @EndWeekno = DATEPART(WK, @EndDate);


				declare  @firstRecord int	
				SET @firstRecord = (@pageNo - 1) * @pageSize 


				IF(@Statusid = 1)
					BEGIN
						SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
								,TimesheetStatus = CASE
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
												  INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
											  WHERE QBT.QBTimesheetID = QB.QBTimesheetID
												   AND EXISTS
											  (
												 SELECT 1
												 FROM InvoiceDetail I WITH (NOLOCK)
												 WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
											  )
										   )
                                          THEN 'Invoice'
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID =
											  (
												 SELECT QBTimesheetID
												 FROM QBTimesheet WITH (NOLOCK)
												 WHERE QBTimesheetID = QB.QBTimesheetID
											  )
										   )
                                          THEN 'Approved'
										  WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1
										   )
                                          THEN 'Rejected'
										  WHEN EXISTS
											(
												SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1
											)
										 THEN 'Pending Approval'
                                          ELSE 'Not Submitted'
                                      END
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN								
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								--Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								--QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (QB.EmploymentMasterID = @EmploymentID)	
								--AND QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno	
								AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
										OR
										((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
										OR ((QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
										OR ((QB.QBTWeekNo >= @EndWeekno AND QB.QBTYear = Year(@EndDate))))
										)))
								--AND QBTH.QBTHoursWorked > 0	
								--AND QBTH.IsDeleted <> 1
								AND NOT EXISTS( SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID)
								AND NOT EXISTS( SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
						
					Order by QB.QBTYear DESC, QB.QBTWeekNo DESC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;

					END
					ELSE IF(@Statusid = 2)
					BEGIN
						SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
								,TimesheetStatus = CASE
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
												  INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
											  WHERE QBT.QBTimesheetID = QB.QBTimesheetID
												   AND EXISTS
											  (
												 SELECT 1
												 FROM InvoiceDetail I WITH (NOLOCK)
												 WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
											  )
										   )
                                          THEN 'Invoice'
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID =
											  (
												 SELECT QBTimesheetID
												 FROM QBTimesheet WITH (NOLOCK)
												 WHERE QBTimesheetID = QB.QBTimesheetID
											  )
										   )
                                          THEN 'Approved'
										  WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1
										   )
                                          THEN 'Rejected'
										  WHEN EXISTS
											(
												SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1
											)
										 THEN 'Pending Approval'
                                          ELSE 'Not Submitted'
                                      END
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								--QBTimesheetWorkedHours QBTH WITH(NOLOCK) ON QBTH.QBTimesheetID = QB.QBTimesheetID INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								--Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								--QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (QB.EmploymentMasterID = @EmploymentID)	
								--AND QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno	
									AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
										OR
										((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
										OR ((QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
										OR ((QB.QBTWeekNo >= @EndWeekno AND QB.QBTYear = Year(@EndDate))))
										)))
								--AND QBTH.QBTHoursWorked > 0	
								--AND QBTH.IsDeleted <> 1
								AND EXISTS( SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID)								
						
					Order by QB.QBTYear DESC, QB.QBTWeekNo DESC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
					END
					ELSE IF(@Statusid = 3)
						BEGIN
							SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
								,TimesheetStatus = CASE
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
												  INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
											  WHERE QBT.QBTimesheetID = QB.QBTimesheetID
												   AND EXISTS
											  (
												 SELECT 1
												 FROM InvoiceDetail I WITH (NOLOCK)
												 WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
											  )
										   )
                                          THEN 'Invoice'
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID =
											  (
												 SELECT QBTimesheetID
												 FROM QBTimesheet WITH (NOLOCK)
												 WHERE QBTimesheetID = QB.QBTimesheetID
											  )
										   )
                                          THEN 'Approved'
										  WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1
										   )
                                          THEN 'Rejected'
										  WHEN EXISTS
											(
												SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1
											)
										 THEN 'Pending Approval'
                                          ELSE 'Not Submitted'
                                      END
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								--QBTimesheetWorkedHours QBTH WITH(NOLOCK) ON QBTH.QBTimesheetID = QB.QBTimesheetID INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								--Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								--QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (QB.EmploymentMasterID = @EmploymentID)	
								--AND QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno	
								AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
										OR
										((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
										OR ((QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
										OR ((QB.QBTWeekNo >= @EndWeekno AND QB.QBTYear = Year(@EndDate))))
										)))
								--AND QBTH.QBTHoursWorked > 0	
								--AND QBTH.IsDeleted <> 1								
								AND EXISTS( SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
						
					Order by QB.QBTYear DESC, QB.QBTWeekNo DESC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
						END	
					ELSE
						BEGIN
							SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
								,TimesheetStatus = CASE
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
												  INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
											  WHERE QBT.QBTimesheetID = QB.QBTimesheetID
												   AND EXISTS
											  (
												 SELECT 1
												 FROM InvoiceDetail I WITH (NOLOCK)
												 WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
											  )
										   )
                                          THEN 'Invoice'
                                          WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetApprovedTxn WITH (NOLOCK)
											  WHERE QBTimesheetID =
											  (
												 SELECT QBTimesheetID
												 FROM QBTimesheet WITH (NOLOCK)
												 WHERE QBTimesheetID = QB.QBTimesheetID
											  )
										   )
                                          THEN 'Approved'
										  WHEN EXISTS
										   (
											  SELECT 1
											  FROM QBTimesheetRejectTxn WITH (NOLOCK)
											  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1
										   )
                                          THEN 'Rejected'
										  WHEN EXISTS
											(
												SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1
											)
										 THEN 'Pending Approval'
                                          ELSE 'Not Submitted'
                                      END
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								--QBTimesheetWorkedHours QBTH WITH(NOLOCK) ON QBTH.QBTimesheetID = QB.QBTimesheetID INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								--Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								--QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (QB.EmploymentMasterID = @EmploymentID)	
								--AND QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno	
								AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
										OR
										((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
										OR ((QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
										OR ((QB.QBTWeekNo >= @EndWeekno AND QB.QBTYear = Year(@EndDate))))
										)))
								--AND QBTH.QBTHoursWorked > 0	
								--AND QBTH.IsDeleted <> 1								
								--AND EXISTS( SELECT 1
								--			  FROM QBTimesheetRejectTxn WITH (NOLOCK)
								--			  WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
						
					Order by QB.QBTYear DESC, QB.QBTWeekNo DESC					
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
						END	
				
		 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO


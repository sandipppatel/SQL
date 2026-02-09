CREATE PROCEDURE [dbo].[Usp_GetAll_TimesheetForPDF]
/*
	Author		:	Shailesh Desai
	Created date:	05 - March - 2021
	Description :	Get All Timesheet For Generate PDF.......
 	Parameters	:	Exec [Usp_GetAll_TimesheetForPDF] 2 , 2865
	Updated By	:	22 March 2023 - Shailesh Desai For getting record of 53 number week data
*/
	@PageNo INT = 1,
	@PageSize INT = 0,
	@ClientID INT = 0,
	@EmploymentID INT = 0,
	@StartDate DATETIME = NULL,
	@EndDate DATETIME = NULL
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
		DECLARE @StartWeekno INT= 0;
        DECLARE @EndWeekno INT= 0;

		DECLARE @yearstart INT = 0;
		DECLARE @yearend INT = 0;

		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, -30, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;

		SET @StartWeekno = DATEPART(WK, @StartDate);
		SET @EndWeekno = DATEPART(WK, @EndDate);

		SET @yearstart = DATEPART(YEAR, @StartDate);
		SET @yearend = DATEPART(YEAR, @EndDate);

				declare  @firstRecord int	
				SET @firstRecord = (@pageNo - 1) * @pageSize 

				SELECT        
						REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
						, CM.ClientName
						, QB.QBTimesheetID
						,(SELECT        SUM(QBTHoursWorked) AS Expr1
							FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
							WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
						,CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
							CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates							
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
                                          ELSE 'Pending'
                                      END
						,COUNT(0) over() as TotalCount
				FROM     QBTimesheet AS QB WITH (NOLOCK)
						 INNER JOIN EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID
						 INNER JOIN CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID 
						 INNER JOIN FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID 						 
				WHERE ((@ClientId <> 0
                        AND QB.ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
                      AND ((@EmploymentID <> 0
                            AND QB.EmploymentMasterID = @EmploymentID)
                           OR (@EmploymentID = 0
                               AND 1 = 1))
					 --AND  QB.QBTWeekNo BETWEEN DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate)
					 --AND  QB.QBTYear BETWEEN @yearstart AND @yearend

					 --Comment By Shailesh Desai On 22 March 2023 for getting 53 Number week data
					 --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
						--				OR
						--				((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
						--				OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
						--				)))
						----END

						AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))
										OR
										((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))
										OR ((QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))
										OR ((QB.QBTWeekNo >= @EndWeekno AND QB.QBTYear = Year(@EndDate))))
										)))
				Order by QB.QBTYear DESC,QB.QBTWeekNo DESC

				Offset @firstRecord rows
				FETCH NEXT @pageSize rows ONLY;
	
		 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO


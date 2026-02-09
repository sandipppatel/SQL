CREATE PROCEDURE [dbo].[Usp_GetAll_PendingTimesheet]
/*
	Author		:	Shailesh Desai
	Created date:	14-08-2017
	Description :	Get All Pending Timesheet.......
 	Parameters	:	Exec [Usp_GetAll_PendingTimesheet] 2 , 2865
*/
	@PageNo INT=1,
	@PageSize INT=0,
	@ClientID INT =0,
	@EmploymentID INT = 0
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
				declare  @firstRecord int	
				SET @firstRecord = (@pageNo - 1) * @pageSize 

				SELECT        
						REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
						, CM.ClientName
						, QB.QBTimesheetID
						,(SELECT        SUM(QBTHoursWorked) AS Expr1
							FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
							WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours

							, CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
							CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
							--, CONVERT(VARCHAR(6), DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, 
							--						(QB.QBTWeekNo-1), + STR(QB.QBTYear) + '-01-01')), 0), 107) + SPACE(1) + '-' + SPACE(1) + CONVERT(VARCHAR(6), DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, 
							--						(QB.QBTWeekNo-1), STR(QB.QBTYear) + '-01-01')), 6), 107) AS WeekDates

						,COUNT(0) over() as TotalCount
				FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
							EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
							CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
							FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID LEFT OUTER JOIN
							QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
				WHERE       (TAT.QBTimesheetID IS NULL)
				AND ((@ClientId <> 0
                        AND QB.ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
                      AND ((@EmploymentID <> 0
                            AND QB.EmploymentMasterID = @EmploymentID)
                           OR (@EmploymentID = 0
                               AND 1 = 1))
				Order by ClientName ASC
				Offset @firstRecord rows
				FETCH NEXT @pageSize rows ONLY;
	
		 SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling 
	END CATCH;
END

GO


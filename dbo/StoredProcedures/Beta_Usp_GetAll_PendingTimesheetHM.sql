CREATE PROCEDURE [Beta_Usp_GetAll_PendingTimesheetHM]
/*
	Author		:	Shailesh Desai
	Created date:	10-06-2020
	Description :	Get All Pending Timesheet For HM.......
 	Parameters	:	Exec [Usp_GetAll_PendingTimesheetHM] 2 , 2865
*/
	@PageNo INT=1,
	@PageSize INT=0,
	@ClientID INT =0,
	@EmploymentID INT = 0,
	@Year INT =0,
	@QBTWeekNo INT = 0,
	@filter INT = 0
AS       
BEGIN          
	BEGIN TRY
		SET NOCOUNT ON; 
				declare  @firstRecord int	
				SET @firstRecord = (@pageNo - 1) * @pageSize 

				if(@filter = 1 OR @filter = 0)
				BEGIN

					SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (TAT.QBTimesheetID IS NULL)
					AND (FSCM.ClientID = @ClientId)                      
						  AND ((@EmploymentID <> 0
								AND QB.EmploymentMasterID = @EmploymentID)
							   OR (@EmploymentID = 0
								   AND 1 = 1))
						AND ((@Year <> 0
								AND QB.QBTYear = @Year)
							   OR (@Year = 0 OR @Year IS NULL
								   AND 1 = 1))
						AND ((@QBTWeekNo <> 0
								AND QB.QBTWeekNo = @QBTWeekNo)
							   OR (@QBTWeekNo = 0
								   AND 1 = 1))
						 AND NOT EXISTS (SELECT 1 FROM QBTimesheetRejectTxn QRT WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
					Order by ClientName ASC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
	
				END
				ELSE if(@filter = 3)
				BEGIN
					SELECT        
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,COUNT(0) over() as TotalCount
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
					WHERE       (TAT.QBTimesheetID IS NULL)
					AND (FSCM.ClientID = @ClientId)                      
						  AND ((@EmploymentID <> 0
								AND QB.EmploymentMasterID = @EmploymentID)
							   OR (@EmploymentID = 0
								   AND 1 = 1))
						AND ((@Year <> 0
								AND QB.QBTYear = @Year)
							   OR (@Year = 0 OR @Year IS NULL
								   AND 1 = 1))
						AND ((@QBTWeekNo <> 0
								AND QB.QBTWeekNo = @QBTWeekNo)
							   OR (@QBTWeekNo = 0
								   AND 1 = 1))
						 AND EXISTS (SELECT 1 FROM QBTimesheetRejectTxn QRT WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
					Order by ClientName ASC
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
							, CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
							CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
							,COUNT(0) over() as TotalCount
				FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
							EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
							CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
							FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
							Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
							QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
				WHERE       (TAT.QBTimesheetID IS NOT NULL)
				AND (FSCM.ClientID = @ClientId)                      
                      AND ((@EmploymentID <> 0
                            AND QB.EmploymentMasterID = @EmploymentID)
                           OR (@EmploymentID = 0
                               AND 1 = 1))
					AND ((@Year <> 0
                            AND QB.QBTYear = @Year)
                           OR (@Year = 0 OR @Year IS NULL
                               AND 1 = 1))
					AND ((@QBTWeekNo <> 0
                            AND QB.QBTWeekNo = @QBTWeekNo)
                           OR (@QBTWeekNo = 0
                               AND 1 = 1))
					 --AND NOT EXISTS (SELECT 1 FROM QBTimesheetRejectTxn QRT WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
				Order by ClientName ASC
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


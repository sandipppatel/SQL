
CREATE PROCEDURE [dbo].[Usp_GetAll_PendingTimesheetHM]
/*
	Author		:	Shailesh Desai
	Created date:	10-06-2020
	Description :	Get All Pending Timesheet For HM.......
 	Parameters	:	Exec [Usp_GetAll_PendingTimesheetHM] 1, 20 , 5300, 2225,2021,19, 1
*/
	@PageNo INT=1,
	@PageSize INT=0,
	@UserID INT =0,	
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
				    ;WITH CTE AS(
					SELECT DISTINCT
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								--, CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								--CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates,								
								QB.QBTYear,
								QB.QBTWeekNo
								,2 AS PortalID
								,'SourcePros' AS PortalName
					FROM     QBTimesheet AS QB WITH (NOLOCK)
								 INNER JOIN EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID 
								INNER JOIN CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID 
								INNER JOIN FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID 
								LEFT OUTER JOIN QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
								left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.EmploymentMasterID = EMM.EmploymentMasterID
								inner join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
								inner join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
								inner join Selection S WITH(NOLOCK)	ON S.SelectionID = MS.SelectionID
								inner join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
								INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
								INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
								INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
								--LEFT OUTER JOIN
								--(SELECT TDUT.DelegateUserID, UserID FROM TimesheetDelegateUserTxn TDUT WITH(NOLOCK)
								--INNER JOIN DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID AND DUT.ISActive = 1 AND (DUT.EndDate IS NULL OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.StartDate AS DATE) AND CAST(DUT.EndDate AS DATE))) AND TDUT.IsDelegateAssign = 2)
								--Delegate ON Delegate.UserID= UM.UserID
					WHERE       (TAT.QBTimesheetID IS NULL) 
								AND QB.IsSubmit = 1
								--AND CHMM.Email = @UserEmail
								AND UM.UserID = @UserID
								--AND (UM.UserID = @UserID OR Delegate.DelegateUserID = @UserID)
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
								 AND RM.TimeSheetEntryID = 2)
								 SELECT *,COUNT(0) over() as TotalCount FROM CTE
					Order by QBTYear DESC,QBTWeekNo DESC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
	
				END
				if(@filter = 3)
				BEGIN
				;WITH CTE AS (
					SELECT    DISTINCT    
							REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
							, CM.ClientName
							, QB.QBTimesheetID
							,(SELECT        SUM(QBTHoursWorked) AS Expr1
								FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
								WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
								, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
								CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
								,QB.QBTYear
								,QB.QBTWeekNo
								,2 AS PortalID
								,'SourcePros' AS PortalName
					FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
								EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
								CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
								FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
								Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
								QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
								left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.EmploymentMasterID = EMM.EmploymentMasterID
								inner join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
								inner join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
								inner join Selection S WITH(NOLOCK)	ON S.SelectionID = MS.SelectionID
								inner join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
								INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
								 INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
								 INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
								-- LEFT OUTER JOIN
								--(SELECT TDUT.DelegateUserID, UserID FROM TimesheetDelegateUserTxn TDUT WITH(NOLOCK)
								--INNER JOIN DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID AND DUT.ISActive = 1 AND (DUT.EndDate IS NULL OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.StartDate AS DATE) AND CAST(DUT.EndDate AS DATE))) AND TDUT.IsDelegateAssign = 2)
								--Delegate ON Delegate.UserID= UM.UserID
					WHERE       (TAT.QBTimesheetID IS NULL)
								--AND CHMM.Email = @UserEmail
								AND UM.UserID = @UserID
							--AND (UM.UserID = @UserID OR Delegate.DelegateUserID = @UserID)                       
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
						 AND RM.TimeSheetEntryID = 2)
						 SELECT *,COUNT(0) over() as TotalCount FROM CTE
					Order by QBTYear DESC, QBTWeekNo DESC
					Offset @firstRecord rows
					FETCH NEXT @pageSize rows ONLY;
	
				END
				ELSE
					BEGIN
					;WITH CTE AS (
						SELECT  DISTINCT      
						REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
						, CM.ClientName
						, QB.QBTimesheetID
						,(SELECT        SUM(QBTHoursWorked) AS Expr1
							FROM            QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
							WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
							, CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
							CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates
							,QB.QBTYear, QB.QBTWeekNo
							,2 AS PortalID
							,'SourcePros' AS PortalName
				FROM     QBTimesheet AS QB WITH (NOLOCK) INNER JOIN
							EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN
							CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN
							FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
							Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN
							QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
							left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.EmploymentMasterID = EMM.EmploymentMasterID
								inner join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
								inner join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
								inner join Selection S WITH(NOLOCK)	ON S.SelectionID = MS.SelectionID
								inner join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
								INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
								 INNER JOIN ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
								 INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
								-- LEFT OUTER JOIN
								--(SELECT TDUT.DelegateUserID, UserID FROM TimesheetDelegateUserTxn TDUT WITH(NOLOCK)
								--INNER JOIN DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID AND DUT.ISActive = 1 AND (DUT.EndDate IS NULL OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.StartDate AS DATE) AND CAST(DUT.EndDate AS DATE)))  AND TDUT.IsDelegateAssign = 2)
								--Delegate ON Delegate.UserID= UM.UserID
				WHERE       (TAT.QBTimesheetID IS NOT NULL)
						--AND CHMM.Email = @UserEmail
						AND UM.UserID = @UserID
						--AND (UM.UserID = @UserID OR Delegate.DelegateUserID = @UserID)                 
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
					AND RM.TimeSheetEntryID = 2
					 --AND NOT EXISTS (SELECT 1 FROM QBTimesheetRejectTxn QRT WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)
					 )
					 SELECT *,COUNT(0) over() as TotalCount FROM CTE
				Order by QBTYear DESC,QBTWeekNo DESC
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


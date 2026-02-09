CREATE PROCEDURE [BETA_Usp_GetAll_PendingTimesheetHMAllPortal]
/*
	Author		:	Shailesh Desai
	Created date:	09-July-2021
	Description :	Get All Portal Pending Timesheet For HM....... 
	Note		:   This SP used from SourceABLED System.
 	Parameters	:	Exec [BETA_Usp_GetAll_PendingTimesheetHMAllPortal]   2150, 1729,0, 2021,28, 1,3
*/
--DECLARE 
	@UserID INT = 0,
	@SPUserID INT = 0,
	@EmploymentID INT = 0,
	@Year INT = 0,
	@QBTWeekNo INT = 0,
	@filter INT = 1, ---- 3 = Reject , 2 = Approved, 1 = Pending
	@PortalID INT  = 3 ---- 1 = SourceAbled,2 = SourcePros, 3 = All
AS
BEGIN
	BEGIN TRY

			SELECT DISTINCT REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName
												, CM.ClientName
												, QB.QBTimesheetID
												,(SELECT        SUM(QBTHoursWorked)  
													FROM            dbo.QBTimesheetWorkedHours AS TSH WITH(NOLOCK)
													WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours								
												, CONVERT(VARCHAR(12), (Select Min(QBTDated) from dbo.QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
												CONVERT(VARCHAR(12), (Select Max(QBTDated) from dbo.QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates,								
												QB.QBTYear,
												QB.QBTWeekNo
												,2 AS PortalID
												,'SourcePros' AS PortalName
										FROM    dbo.QBTimesheet AS QB WITH (NOLOCK)
													 INNER JOIN dbo.EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID 
													INNER JOIN dbo.CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID 
													INNER JOIN dbo.FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
													Inner Join dbo.FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID 
													LEFT OUTER JOIN dbo.QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
													left outer join dbo.EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK)	ON EOTxn.EmploymentMasterID = EMM.EmploymentMasterID
													inner join dbo.OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
													inner join dbo.MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
													inner join dbo.Selection S WITH(NOLOCK)	ON S.SelectionID = MS.SelectionID
													inner join dbo.RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
													INNER JOIN dbo.RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.RequirementID = RM.RequirementID
													INNER JOIN dbo.ClientHiringManagerMaster CHMM WITH (NOLOCK) ON CHMM.ClientHiringManagerID = RHMT.ClientHiringManagerID
													INNER JOIN dbo.UserMaster UM WITH (NOLOCK) ON UM.UserEmail = CHMM.Email
													--LEFT OUTER JOIN
													--(SELECT TDUT.DelegateUserID, UserID FROM TimesheetDelegateUserTxn TDUT WITH(NOLOCK)
													--INNER JOIN DelegateUserDateTxn DUT WITH(NOLOCK) ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID AND DUT.ISActive = 1 AND (DUT.EndDate IS NULL OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.StartDate AS DATE) AND CAST(DUT.EndDate AS DATE))) AND TDUT.IsDelegateAssign = 2)
													--Delegate ON Delegate.UserID= UM.UserID
										WHERE      ((@filter = 2  AND (TAT.QBTimesheetID IS NOT NULL))
														OR (@filter in (1,3) AND (TAT.QBTimesheetID IS NULL)))
										 
													AND ((@filter = 1 AND QB.IsSubmit = 1)
															OR (@filter <> 1 and 1 = 1)) 

													AND UM.UserID = @SPUserID
													--AND (UM.UserID = @UserID OR Delegate.DelegateUserID = @UserID)
													  AND ((@EmploymentID > 0
															AND QB.EmploymentMasterID = @EmploymentID)
														   OR (@EmploymentID = 0
															   AND 1 = 1))
													AND ((@Year > 0
															AND QB.QBTYear = @Year)
														   OR (@Year = 0 OR @Year IS NULL
															   AND 1 = 1))
													AND ((@QBTWeekNo > 0
															AND QB.QBTWeekNo = @QBTWeekNo)
														   OR (@QBTWeekNo = 0
															   AND 1 = 1))
													AND ((@filter = 1 
															AND NOT EXISTS (SELECT 1 FROM dbo.QBTimesheetRejectTxn QRT WITH(NOLOCK) WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1))
														OR (@filter = 3 
															AND EXISTS (SELECT 1 FROM dbo.QBTimesheetRejectTxn QRT WITH(NOLOCK) WHERE QRT.QBTimesheetID = QB.QBTimesheetID AND IsReject = 1))
														OR (@filter = 2 and 1=1)
														)
													 AND RM.TimeSheetEntryID = 2

		END TRY
		BEGIN CATCH 
			EXEC uspErrorHandling 
		END CATCH

END

GO


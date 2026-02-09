-- =============================================      
CREATE PROCEDURE [Usp_SC_GetAll_Timesheet]
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 22-04-2022      
-- Description: Get all timesheet data      
-- EXEC Usp_SC_GetAll_Timesheet 1, 10, 'suchit-pfizer@yopmail.com', 2025, 0, 2    
/* History =============================================      
 Author   Date   Description      
 Suchit   20-06-2022  Revert Date Filter      
 Suchit   28-12-2022  Update Where Condition      
*/
@PageNo INT = 1,
@PageSize INT = 10,
@UserEmail AS VARCHAR(255) = NULL,
@Year AS INT = NULL,
@WeekNo AS INT = 0,
@TimeSheetStatus AS INT = NULL ---- 3 = Reject , 2 = Approved, 1 = Pending      
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @FirstRecord INT
		SET @FirstRecord = (@PageNo - 1) * @PageSize;

		DECLARE @UserID INT = 0;
		SET @UserID = (SELECT TOP 1
				UserID
			FROM UserMaster WITH (NOLOCK)
			WHERE UserEmail = @UserEmail);

		SELECT
			EmployeeName = REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, ''))
		   ,FSCM.ClientName
		   ,TimesheetID = QB.QBTimesheetID
		   ,TotalHours = (SELECT
					SUM(QBTHoursWorked)
				FROM dbo.QBTimesheetWorkedHours AS TSH WITH (NOLOCK)
				WHERE (QBTimesheetID = QB.QBTimesheetID
				AND IsDeleted = 0))
		   ,WeekDates = CONVERT(VARCHAR(12), (SELECT
					MIN(QBTDated)
				FROM dbo.QBTimesheetWorkedHours QH WITH (NOLOCK)
				WHERE QH.QBTimesheetID = QB.QBTimesheetID
				AND IsDeleted = 0)
			, 107) + SPACE(1) + '-' + SPACE(1) + CONVERT(VARCHAR(12), (SELECT
					MAX(QBTDated)
				FROM dbo.

				QBTimesheetWorkedHours QH WITH (NOLOCK)
				WHERE QH.QBTimesheetID = QB.QBTimesheetID
				AND IsDeleted = 0)
			, 107)
		   ,[Year] = QB.QBTYear
		   ,WeekNo = QB.QBTWeekNo
		   ,TotalCount = COUNT(0) OVER ()
		FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
		INNER JOIN UserMaster UM WITH (NOLOCK)
			ON UM.UserEmail = CHMM.Email
		INNER JOIN FinanceSourceProsClientMapping AS CM WITH (NOLOCK)
			ON CM.ClientID = CHMM.ClientID
		INNER JOIN FinanceClientMaster FSCM WITH (NOLOCK)
			ON FSCM.FinanceClientID = CM.FinanceClientID
		INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK)
			ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
		INNER JOIN RequirementMaster RM WITH (NOLOCK)
			ON RM.RequirementID = RHMT.RequirementID

		INNER JOIN Selection S WITH (NOLOCK)
			ON S.RequirementID = RM.RequirementID
		INNER JOIN CandidateMaster AS CMM WITH (NOLOCK)
			ON CMM.CandidateID = S.CandidateID
		INNER JOIN MultipleSelection MS WITH (NOLOCK)
			ON MS.SelectionID = S.SelectionID
		INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK)
			ON OAT.MultipleSelectionID = MS.MultipleSelectionID
		LEFT JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK)
			ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
		INNER JOIN EmploymentMaster EMM WITH (NOLOCK)
			ON EMM.EmploymentMasterID = EOTxn.EmploymentMasterID
		INNER JOIN QBTimesheet QB WITH (NOLOCK)
			ON QB.EmploymentMasterID = EMM.EmploymentMasterID
		LEFT JOIN QBTimesheetApprovedTxn TAT WITH (NOLOCK)
			ON TAT.QBTimesheetID = QB.QBTimesheetID
		LEFT OUTER JOIN (SELECT
				TDUT.DelegateUserID
			   ,UserID
			FROM TimesheetDelegateUserTxn TDUT WITH (NOLOCK)
			INNER JOIN DelegateUserDateTxn DUT WITH (NOLOCK)
				ON DUT.TimesheetDelegateUserTxnID = TDUT.TimesheetDelegateUserTxnID
				AND DUT.ISActive = 1
				AND (DUT.enddate IS NULL
				OR (CAST(GETDATE() AS DATE) BETWEEN CAST(DUT.startdate AS DATE)
				AND CAST(DUT.enddate AS DATE)))
				AND TDUT.IsDelegateAssign = 2) Delegate
			ON Delegate.UserID = UM.UserID
		WHERE (UM.UserID = @UserID
		OR Delegate.DelegateUserID = @UserID)
		AND ((@TimeSheetStatus = 2
		AND (TAT.QBTimesheetID IS NOT NULL))
		OR (@TimeSheetStatus IN (1, 3)
		AND (TAT.QBTimesheetID IS NULL)))
		--AND ((@TimeSheetStatus = 1 AND QB.IsSubmit = 1)      
		--  OR (@TimeSheetStatus <> 1 and 1 = 1))       

		AND ((@Year > 0
		AND QB.QBTYear = @Year)
		OR (@Year = 0
		OR @Year IS NULL
		AND 1 = 1))
		AND ((@WeekNo > 0
		AND QB.QBTWeekNo = @WeekNo)
		OR (@WeekNo = 0
		AND 1 = 1))
		AND ((@TimeSheetStatus = 1
		AND NOT EXISTS (SELECT
				1
			FROM QBTimesheetRejectTxn QRT WITH (NOLOCK)
			WHERE QRT.QBTimesheetID = QB.QBTimesheetID
			AND IsReject = 1)
		)
		OR (@TimeSheetStatus = 3
		AND EXISTS (SELECT
				1
			FROM QBTimesheetRejectTxn QRT WITH (NOLOCK)
			WHERE QRT.QBTimesheetID = QB.QBTimesheetID
			AND IsReject = 1)
		)
		OR (@TimeSheetStatus = 2
		AND 1 = 1)
		)
		-- AND RM.TimeSheetEntryID = 2       
		ORDER BY QBTYear DESC, QBTWeekNo DESC

		OFFSET @FirstRecord ROWS
		FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO


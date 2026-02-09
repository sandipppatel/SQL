CREATE PROCEDURE [Usp_SC_Get_Timesheet_Supervisor]
-- =============================================      
-- Author:  Suchit Khunt      
-- Create date: 19-03-2024     
-- Description: Get all hm email     
-- EXEC Usp_SC_Get_Timesheet_Supervisor 72297 
-- =============================================   
@QBTimesheetID INT = 1
AS
BEGIN
	SELECT
		CHMM.Email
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
	WHERE QB.QBTimesheetID = @QBTimesheetID;
END

GO


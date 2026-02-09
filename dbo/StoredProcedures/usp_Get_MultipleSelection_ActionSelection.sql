

CREATE PROCEDURE [usp_Get_MultipleSelection_ActionSelection] 
/*
Author		:	Nehal
Created ON.	:	01/11/2015
Description :	Get usp_Get_MultipleSelection_ActionSelection
Parameter	:	exec [usp_Get_MultipleSelection_ActionSelection] 
					--Will provide you param soon   
*/
 @ActionTaken INT = 0,
 @SelectionID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		--Need to include more fields, query is remaining
		SELECT 		MS.MultipleSelectionID, 
				MS.UserID, 
				SCD.SubmissionConfirmedDetailID,	
				PTXN.ProspectiveTXNID,
				PMST.Amount,
				PMST.PayRateID,
				PMST.ProspectiveID,
				SMSC.SubmissionComment,
				STXN.SubmissionTXNID,
				SMST.BillRateFromClient AS 'SubmissionBillRate',
				SMST.PayRateToCandidate AS 'SubmissionPayRate',
				--SMST.PayRateTypeID AS 'SubmissionPRType',
				SubmissionPRType = CASE WHEN SMST.PayRateTypeID = 1 THEN 'Hourly'
											WHEN SMST.PayRateTypeID = 2 THEN 'Weekly'
											WHEN SMST.PayRateTypeID = 3 THEN 'BiWeekly'
											WHEN SMST.PayRateTypeID = 4 THEN 'Monthly'
											WHEN SMST.PayRateTypeID = 5 THEN 'Yearly'											
										ELSE
											 'Open'
										END,
				--PRTM.PayRateTypeText As 'SubmissionPRType',
				RM.ClientID,
				ORTXN.OfferReceivedTXNID,
				ORM.IsOfferReceived As 'IsOfferReceived',
				ORI.BillRateFromClient As 'OfferReceivedBR',
				ORI.PayRateToCandidate AS 'OfferReceivedPR',
				ORI.PayRateTypeID As 'OfferReceivedPRType',
				ORI.OfferReceivedStartDate As 'OfferReceivedStartDate',
				ORI.OfferReceivedEndDate As 'OfferReceivedEndDate'
		FROM [dbo].MultipleSelection MS WITH (NOLOCK)
			LEFT OUTER JOIN [dbo].Selection SEL WITH (NOLOCK) ON MS.SelectionID = SEL.SelectionID
			LEFT OUTER JOIN [dbo].SubmissionConfirmedDetail SCD WITH (NOLOCK) ON SCD.SelectionID = SEL.SelectionID
			INNER JOIN [dbo].CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SEL.CandidateID
			INNER JOIN [dbo].RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SEL.RequirementID
			LEFT OUTER JOIN [dbo].UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
			LEFT OUTER JOIN [dbo].ProspectiveTXN PTXN WITH (NOLOCK) ON PTXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].ProspectiveMaster PMST WITH (NOLOCK) ON PMST.ProspectiveID = PTXN.ProspectiveID			
			LEFT OUTER JOIN [dbo].SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].SubmissionMaster SMST WITH (NOLOCK) ON SMST.SubmissionID = STXN.SubmissionID
			LEFT OUTER JOIN [dbo].SubmissionComment SMSC WITH (NOLOCK) ON SMST.SubmissionID = SMSC.SubmissionID
			LEFT OUTER JOIN [dbo].InterviewTXN ITXN WITH (NOLOCK) ON ITXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].OfferReceivedTXN ORTXN WITH (NOLOCK) ON ORTXN.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].OfferReceivedMaster ORM WITH (NOLOCK) ON ORM.OfferReceivedID = ORTXN.OfferReceivedID
			LEFT OUTER JOIN [dbo].OfferReceivedInformation ORI WITH (NOLOCK) ON ORI.OfferReceivedID = ORTXN.OfferReceivedID
			LEFT OUTER JOIN [dbo].OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].ShortlistedMaster SLM WITH (NOLOCK) ON SLM.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].NotSubmittedMaster NSM WITH (NOLOCK) ON NSM.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN [dbo].PayRateTypeMaster PRTM WITH (NOLOCK) ON SMST.PayRateTypeID = PRTM.PayRateTypeID
		WHERE
		 MS.ActionTaken = @ActionTaken AND MS.SelectionID = @SelectionID
	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


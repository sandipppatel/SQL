

CREATE PROCEDURE [usp_Get_SubmissionConfirmedDtl_BySelection] 
/*
Author		:	Nehal
Created ON.	:	01/11/2016
Description :	Get Submission Confirmation Detail by Selection
Parameter	:	exec [usp_Get_SubmissionConfirmedDtl_BySelection] 7033833
					--Will provide you param soon   
*/ 
 @SelectionID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		SELECT distinct
			scd.SubmissionConfirmedDetailID,
			scd.SelectionID,
			scd.JoiningTimeText,
			scd.IsConfirmationReceived,
			scd.ConfRcvDetail,
			scd.IsReferenceReceived,
			scd.RefRcvDetail,
			scd.Nationality,
			scd.IsCrimeAdmitted,
			scd.CrimeDetail,
			scd.ReasonForChange,
			scd.IsSubmittedIn3MonthsForClient,
			scd.SubmissionDetail,
			scd.IsGraduate,
			scd.EducationDetail,
			scd.CanProvideEducationProof,
			scd.AnyOtherInterviewOrJobOffer,
			scd.Transportation,
			scd.DeviceConfirmation,
			scd.DressCode,
			scd.ManufacturingEnvironment,
			scd.Attendance,
			scd.Keypoints,
			SMST.BillRateFromClient AS 'SubmissionBillRate',
			SMST.PayRateToCandidate AS 'SubmissionPayRate',
			SMST.PayRateTypeID AS 'SubmissionPRType',
			SMSC.SubmissionComment
		FROM SubmissionConfirmedDetail scd
		left outer join MultipleSelection ms on ms.SelectionID=scd.SelectionID and ActionTaken=3
		left outer join SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = MS.MultipleSelectionID
		left outer join SubmissionMaster SMST WITH (NOLOCK) ON SMST.SubmissionID = STXN.SubmissionID
		left outer join SubmissionComment SMSC WITH (NOLOCK) ON SMST.SubmissionID = SMSC.SubmissionID
			
		WHERE scd.SelectionID = @SelectionID

	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


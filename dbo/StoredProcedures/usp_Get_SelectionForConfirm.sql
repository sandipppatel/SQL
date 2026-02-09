CREATE PROCEDURE [usp_Get_SelectionForConfirm] 
/*
Author		:	Nehal
Created ON.	:	01/11/2016
Description :	usp_Get_SelectionForConfirm
Parameter	:	exec [usp_Get_SelectionForConfirm] 
					--Will provide you param soon   
*/ 
 @SelectionID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
			--Please check we dont need all these joins
			SELECT SEL.CandidateID
				,SEL.RequirementID
				,SEL.PriorityID
				,Sel.SelectionID
				,SS.ActionID
			FROM SELECTION SEL WITH (NOLOCK)
			Left Join SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = SEL.SelectionID
					--LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON SEL.SelectionID = MS.SelectionID
					--LEFT OUTER JOIN ProspectiveTXN PTXN WITH (NOLOCK) ON PTXN.MultipleSelectionID = MS.MultipleSelectionID
					--LEFT OUTER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = PTXN.ProspectiveID
					--LEFT OUTER JOIN CandidateBackGroundCheck CBGCHK WITH (NOLOCK) ON PM.ProspectiveID = CBGCHK.ProspectiveID
					--LEFT OUTER JOIN SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = MS.MultipleSelectionID
					--LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = STXN.SubmissionID
					--LEFT OUTER JOIN SubmissionComment SC WITH (NOLOCK) ON SC.SubmissionID = SM.SubmissionID
			WHERE SEL.SelectionID = @SelectionID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


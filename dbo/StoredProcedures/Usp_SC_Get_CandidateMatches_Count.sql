
CREATE PROCEDURE [Usp_SC_Get_CandidateMatches_Count]
-- =============================================
-- Author:		vishakha Thorave
-- Create date:	03/17/2022
-- Description:	send email alert based on subscirbe score set
---EXEC Usp_SC_Get_CandidateMatches_Count 3648
-- =============================================
@RequirementID INT =0
AS
	BEGIN
		BEGIN TRY
			SET NOCOUNT ON;
			SELECT
               COUNT(CASE
					WHEN SS.ActionID = 3 AND
					     SM.SubmissionStatus = 2 THEN SS.ActionID
				    END) AS 'Submission'
			   ,COUNT(CASE
					WHEN SS.ActionID = 3 AND
						SM.SubmissionStatus = 1 THEN SS.ActionID
				    END) AS 'ReadyToSubmit'
			   ,COUNT(CASE SS.ActionID
					WHEN 4 THEN SS.ActionID
				    END) AS 'Shortlisted'
			   ,COUNT(CASE SS.ActionID
					WHEN 5 THEN SS.ActionID
				    END) AS 'Interview'			 			 
			   ,(select count(CD.CandidateID) from ResumeMatch RM WITH (NOLOCK)				
			      inner JOIN CandidateMaster CD WITH (NOLOCK)
			      ON RM.CandidateID =CD.CandidateID where RM.RequirementID =s.RequirementID 
				  group by RM.RequirementID) as PotentialMatches
			FROM SingleSelection SS WITH (NOLOCK)
			INNER JOIN MultipleSelection MS WITH (NOLOCK)
				ON MS.SelectionID = SS.SelectionID
				AND SS.ActionID = MS.ActionTaken
			INNER JOIN Selection S WITH (NOLOCK)
				ON S.SelectionID = SS.SelectionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK)
				ON CM.CandidateID = S.CandidateID
			INNER JOIN ActionMaster AM WITH (NOLOCK)
				ON SS.actionID = AM.ActionID
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK)
				ON UM.UserID = MS.UserID
			LEFT OUTER JOIN CandidateResume CR WITH (NOLOCK)
				ON CR.CandidateID = CM.CandidateID
			LEFT OUTER JOIN SubmissionTXN sTxn WITH (NOLOCK)
				ON sTxn.MultipleSelectionID = MS.MultipleSelectionID
			LEFT OUTER JOIN SubmissionMaster SM WITH (NOLOCK)
				ON SM.SubmissionID = sTxn.SubmissionID						
               WHERE S.RequirementID = @RequirementID group by S.RequirementID

      END TRY
      BEGIN CATCH
           EXEC uspErrorHandling;
      END CATCH;
END;

GO


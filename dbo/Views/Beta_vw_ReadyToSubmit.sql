
  
  
CREATE VIEW [dbo].[Beta_vw_ReadyToSubmit]  
as         
SELECT s.RequirementID,  
		ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NOT NULL THEN 1 END), 0) AS RangamWorksReadyToSubmit,
	ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NULL THEN 1 END), 0) AS ReadyToSubmit
     FROM dbo.Selection S WITH (NOLOCK)  
     INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
     INNER JOIN dbo.MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
     INNER JOIN dbo.SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID  
     INNER JOIN dbo.SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
	 LEFT JOIN dbo.CandidateRangamworksTxn AS CRT WITH (NOLOCK) 
		ON CRT.CandidateID = S.CandidateID
     WHERE ss.ActionID = 3  
      AND SM.SubmissionStatus = 1  
     group by s.RequirementID

GO


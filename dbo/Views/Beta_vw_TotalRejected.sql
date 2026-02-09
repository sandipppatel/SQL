
CREATE VIEW [dbo].[Beta_vw_TotalRejected]  
as           
 SELECT  S.RequirementID,
	ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NOT NULL THEN 1 END), 0) AS RangamWorksTotalRejected,
	ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NULL THEN 1 END), 0) AS TotalRejected
      FROM dbo.Selection AS S WITH (NOLOCK)   
       INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
       INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID   
       INNER JOIN dbo.RejectedMaster AS RJT WITH (NOLOCK) ON RJT.MultipleSelectionID = MS.MultipleSelectionID       LEFT JOIN dbo.CandidateRangamworksTxn AS CRT WITH (NOLOCK) 
			ON CRT.CandidateID = S.CandidateID   
      WHERE (SS.ActionID = 9)          
     Group by S.RequirementID

GO


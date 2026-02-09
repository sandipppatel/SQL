
CREATE VIEW [dbo].[Beta_vw_TotalSubmission]  
AS  
/*  
  Update By: Haresh Kyada  
  Date Created  : 01-OCT-2025  
  Description   : RangamWorks Group policy apply for role  
*/

SELECT 
    S.RequirementID,
	ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NOT NULL THEN 1 END), 0) AS RangamWorksSubmission,
	ISNULL(COUNT(CASE WHEN CRT.CandidateID IS NULL THEN 1 END), 0) AS TotalSubmission
FROM dbo.Selection AS S WITH (NOLOCK)
INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) 
    ON SS.SelectionID = S.SelectionID
INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) 
    ON S.SelectionID = MS.SelectionID
INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) 
    ON ST.MultipleSelectionID = MS.MultipleSelectionID
INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 
    ON SM.SubmissionID = ST.SubmissionID
LEFT JOIN dbo.CandidateRangamworksTxn AS CRT WITH (NOLOCK) 
    ON CRT.CandidateID = S.CandidateID
WHERE 
    SS.ActionID >= 3
    AND SS.ActionID NOT IN (8, 9)
    AND SM.SubmissionStatus = 2
GROUP BY 
    S.RequirementID

GO


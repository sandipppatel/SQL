CREATE VIEW [dbo].[vw_CandidateActionStatus]
 as
SELECT   s.CandidateID, Concat(CM.FirstName,' ' ,CM.LastName) CandidateName , RM.RequirementCode ,  AM.ActionName, MS.ActionTakenDate from ActionMaster AM WITH(NOLOCK)
						INNER JOIN SingleSelection SS WITH(NOLOCK) on SS.ActionID = AM.ActionID
						INNER JOIN MultipleSelection MS WITH(NOLOCK) on Ms.SelectionID=SS.SelectionID and ss.ActionID=Ms.ActionTaken  
						INNER JOIN Selection S WITH(NOLOCK) on S.SelectionID = SS.SelectionID
						INNER JOIN RequirementMaster RM WITH(NOLOCK) on S.RequirementID = RM.RequirementID
						INNER JOIN CandidateMaster CM WITH(NOLOCK) on S.CandidateID = CM.CandidateID

GO


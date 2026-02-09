CREATE VIEW [dbo].[vw_RestrictReferredCandidatesToSubmitOnOtherClients]
AS
SELECT CM.CandidateID, RM.ClientID, RM.RequirementID
FROM dbo.CandidateMaster CM WITH(NOLOCK)
INNER JOIN Selection S WITH(NOLOCK) ON S.CandidateID = CM.CandidateID
INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
WHERE (CandidateSourceMasterID = 6) AND (CandidateSourceTxnID = 6) AND (CM.ClientID IS NOT NULL) AND (CM.ClientID <> 0) AND (CM.ClientID <> - 1)

GO


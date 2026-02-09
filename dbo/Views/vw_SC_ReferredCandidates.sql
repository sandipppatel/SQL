CREATE VIEW [dbo].[vw_SC_ReferredCandidates]
AS
SELECT        CandidateID, ClientID
FROM            dbo.CandidateMaster
WHERE        (CandidateSourceMasterID = 6) AND (CandidateSourceTxnID = 6) AND (ClientID IS NOT NULL) AND (ClientID <> 0) AND (ClientID <> - 1)

GO


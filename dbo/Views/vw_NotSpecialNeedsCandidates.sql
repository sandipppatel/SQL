CREATE VIEW [dbo].[vw_NotSpecialNeedsCandidates]
AS
SELECT        CandidateId, CandidateTypeId
FROM            dbo.CandidateTypeTxn WITH(NOLOCK)
WHERE        CandidateTypeId = 4

GO


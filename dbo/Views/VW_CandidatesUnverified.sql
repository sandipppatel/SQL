CREATE view [dbo].[VW_CandidatesUnverified] as

SELECT
    CM.CandidateID,
	CM.ClientID,
	CM.CompanyID,
    CM.FirstName,
    CM.LastName,
    CM.Email,
	FORMAT(CM.CreatedDate,'yyyy-MM-dd') AS CreatedDate
FROM 
    CandidateMaster CM WITH (NOLOCK)
where 
	(VerifiedByEmail is null or VerifiedByEmail  = 0) and Email is not null

GO


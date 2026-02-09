
CREATE VIEW [dbo].[vw_SC_EmailToCandidate]  
WITH schemabinding
AS  
SELECT        EmailToCandidateID, RequirementID, CompanyID  
FROM            dbo.EmailToCandidate WITH(NOLOCK)

GO


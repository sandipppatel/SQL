
CREATE VIEW [dbo].[vw_EmailToCandidate]  
----WITH schemabinding  
as  
Select EmailToCandidateID,  RequirementID, CompanyID from  [dbo].EmailToCandidate WITH(NOLOCK)

GO


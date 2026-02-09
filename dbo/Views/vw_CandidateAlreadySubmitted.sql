CREATE VIEW [dbo].[vw_CandidateAlreadySubmitted]
AS
     SELECT DISTINCT S.CandidateID,
            S.RequirementID
     FROM Selection S WITH (NOLOCK);

GO


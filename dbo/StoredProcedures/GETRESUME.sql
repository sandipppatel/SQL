CREATE PROCEDURE [GETRESUME] @ID NUMERIC AS
  SELECT [DisplayCandidateResume].[CandidateID],
  [DisplayCandidateResume].[HTMLResumeContent]
   FROM [DisplayCandidateResume] WITH (NOLOCK)
   WHERE [DisplayCandidateResume].[CandidateID] =    @ID

GO


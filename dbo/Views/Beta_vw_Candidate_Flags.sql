CREATE VIEW [dbo].[Beta_vw_Candidate_Flags]
AS

SELECT CandidateID, 
	SUM(CASE WHEN cfg.FlagID = 5 THEN 1 ELSE 0 END) AS Hotlisted 
	,SUM(CASE WHEN cfg.FlagID = 14 THEN 1 ELSE 0 END) AS DNC
	,SUM(CASE WHEN cfg.FlagID = 11 THEN 1 ELSE 0 END) AS UnSubscribed
	,SUM(CASE WHEN cfg.FlagID = 2 THEN 1 ELSE 0 END) AS UnSubscribedSMS	
	,SUM(CASE WHEN cfg.FlagID = 6 THEN 1 ELSE 0 END) AS IsReadyFor401k
	,SUM(CASE WHEN cfg.FlagID = 19 THEN 1 ELSE 0 END) AS IsVeterans
	,SUM(CASE WHEN cfg.FlagID = 27 THEN 1 ELSE 0 END) AS IsTalentShowcase
FROM dbo.CandidateFlag AS cfg WITH (NOLOCK)	
WHERE  (FlagID IN (2,5,6,11,14,19,27))
GROUP BY CandidateID

GO


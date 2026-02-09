

CREATE VIEW [dbo].[Beta_vw_FlagCandidateList]
		AS
			------------- Those candidate can not search while searching operation.  
			------ Archive = 4, Blacklist = 8, Unsubscribe = 11, DNC = 14
			SELECT DISTINCT candidateID 
					FROM CandidateFlag  WITH (NOLOCK)
					WHERE FlagID IN (4,8,11,14)
					----- Commented by Sandip patel on 16-06-2016 for DNC Candidate Should not be search. --------

GO


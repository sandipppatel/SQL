CREATE VIEW [dbo].[vw_SC_FlagCandidateList]
		AS
			------------- Those candidate can not search while searching operation.  
			------ Archive = 4, Unsubscribe = 8, DNC = 9, Not hireable = 10, Inactive = 11, 
			------ Added 12 = Unsubscribe from marketing emails --- Addedby Sandip Patel.
			SELECT DISTINCT candidateID 
					FROM CandidateFlag  WITH (NOLOCK)
					WHERE FlagID IN (4,8,9,10,11,12)
					----- Commented by Sandip patel on 16-06-2016 for DNC Candidate Should not be search. --------

GO




CREATE VIEW [dbo].[Beta_vw_CandidateJobTypes]
as
Select   CM.CandidateID, JobTypes = isnull(STUFF((
					SELECT ', ' + LTRIM(RTRIM(Convert(varchar(500), jm.JobTypeText)))
					FROM CandidateJobtypeTxn JTM WITH (NOLOCK) 
					INNER JOIN JobTypeMaster jm WITH (NOLOCK) ON jm.JobTypeID= jtm.JobTypeID
					where jtm.CandidateID = cM.CandidateID
					FOR XML Path('')
					), 1, 1, '') ,'')
From CandidateMaster CM

GO


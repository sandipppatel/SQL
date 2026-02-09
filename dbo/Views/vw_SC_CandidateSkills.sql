CREATE VIEW [dbo].[vw_SC_CandidateSkills]
as
Select   CM.CandidateID, CandidateSkills= isnull(STUFF((
					SELECT ', ' + LTRIM(RTRIM(Convert(varchar(500),sm.SkillName)))
					FROM SkillMaster SM WITH (NOLOCK)
					INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
					INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
					INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
					WHERE CR.CandidateID = Cm.CandidateID
					FOR XML Path('')
					), 1, 1, ''),'') 
From CandidateMaster CM WITH(NOLOCK)

GO


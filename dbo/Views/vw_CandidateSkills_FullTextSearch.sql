

CREATE VIEW [dbo].[vw_CandidateSkills_FullTextSearch]
as
Select CM.CandidateID, 
CASE WHEN EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK) WHERE CandidateID = Cm.CandidateID)
    THEN 
		   ISNULL(STUFF(( SELECT '" OR "' + LTRIM(sm.SkillName)
					FROM SkillMaster SM WITH (NOLOCK)
					CROSS APPLY (Select SkillID,SkillsID from SkillDetail   WITH (NOLOCK) WHERE SkillID = SM.SkillID) sd 
					CROSS APPLY (SELECT SkillsID,ResumeID FROM ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD.SkillsID ) RS 
					CROSS APPLY (SELECT ResumeID FROM CandidateResume WITH (NOLOCK) WHERE ResumeID = RS.ResumeID AND CandidateID = Cm.CandidateID ) CR 
					WHERE LTRIM(sm.SkillName) <> '' OR sm.SkillName is not null
		 FOR XML Path('')), 1, 5, ''),'') + '"'
    ELSE NULL END CandidateSkills
From CandidateMaster CM  WITH (NOLOCK)

GO


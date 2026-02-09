


CREATE VIEW [dbo].[vw_CandidateSkills_new]
as
Select CM.CandidateID, 
CASE WHEN EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK) WHERE CandidateID = Cm.CandidateID)
    THEN 
		    isnull(STUFF(( SELECT top 3 ', ' + LTRIM(sm.SkillName)
					FROM SkillMaster SM WITH (NOLOCK)
					CROSS APPLY (Select SkillID,SkillsID from SkillDetail   WITH (NOLOCK) WHERE SkillID = SM.SkillID) sd 
					CROSS APPLY (SELECT SkillsID,ResumeID FROM ResumeSkills WITH (NOLOCK) WHERE SkillsID = SD.SkillsID ) RS 
					CROSS APPLY (SELECT ResumeID FROM CandidateResume WITH (NOLOCK) WHERE ResumeID = RS.ResumeID AND CandidateID = Cm.CandidateID ) CR 
		 FOR XML Path('')), 1, 1, ''),'') 
    ELSE NULL END CandidateSkills
From CandidateMaster CM  WITH (NOLOCK)

GO


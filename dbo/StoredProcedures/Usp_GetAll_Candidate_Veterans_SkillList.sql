


CREATE PROCEDURE [Usp_GetAll_Candidate_Veterans_SkillList] 
/*
Author		:	Haresh Kyada
Created ON.	:	12/06/2017
Description :	Veteran Candidate Skill List
Parameter	:	exec [Usp_GetAll_Candidate_Veterans_SkillList]
				
*/
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
		SELECT SM.SkillID
		 ,SkillName=SM.SkillName+'('+ CONVERT(VARCHAR(15), COUNT(0))+')' from SkillMaster SM WITH(NOLOCK)
		inner join SkillDetail SD WITH(NOLOCK)
			ON SD.SkillID=SM.SkillID
		INNER JOIN ResumeSkills RS WITH(NOLOCK)
			ON RS.SkillsID=SD.SkillsID
		INNER JOIN CandidateResume CR WITH(NOLOCK)
			ON CR.ResumeID=RS.ResumeID
		INNER JOIN CandidatePortal CP WITH(NOLOCK)
			ON CP.CandidateID=CR.CandidateID
		LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) 
			ON CCT.candidateID=CR.CandidateID 
		LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			ON AM.addressID = CCT.addressID
			
		WHERE CP.PortalNameID=12 and am.AddressID is not null
		GROUP BY SM.SkillName,SM.SkillID 
		order by count(0)desc
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


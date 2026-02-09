CREATE PROCEDURE [Usp_GetAll_Candidate_SkillList] 
/*
Author		:	Haresh Kyada
Created ON.	:	01/08/2017
Description :	Candidate Skill List
Parameter	:	exec [Usp_GetAll_Candidate_SkillList]
				
*/
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
	declare @UpdateDate datetime=DATEADD(day,-(365*2),getdate())

		SELECT SM.SkillID
		 ,SkillName=SM.SkillName+'('+ CONVERT(VARCHAR(15), COUNT(0))+')' from SkillMaster SM WITH(NOLOCK)
		inner join SkillDetail SD WITH(NOLOCK)
			ON SD.SkillID=SM.SkillID
		INNER JOIN ResumeSkills RS WITH(NOLOCK)
			ON RS.SkillsID=SD.SkillsID
		INNER JOIN CandidateResume CR WITH(NOLOCK)
			ON CR.ResumeID=RS.ResumeID
		INNER JOIN CandidateMaster CM WITH(NOLOCK)
			ON CM.CandidateID=cr.CandidateID
		LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) 
			ON CCT.candidateID=CR.CandidateID 
		LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			ON AM.addressID = CCT.addressID			
		WHERE am.AddressID is not null
		and cm.ProfileUpdatedOn>=@UpdateDate 
		GROUP BY SM.SkillName,SM.SkillID 
		order by count(0)desc
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


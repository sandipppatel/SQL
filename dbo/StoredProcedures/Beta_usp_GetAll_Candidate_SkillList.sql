CREATE PROCEDURE [Beta_usp_GetAll_Candidate_SkillList] 
/*
Author		:	Haresh Kyada
Created ON.	:	01/07/2020
Description :	Candidate Skill List
Parameter	:	exec [Beta_usp_GetAll_Candidate_SkillList]
--Change Histroy 
--Sr.No          Name                 Date                 Change                Reason
--01           Sunil Jadhav         09 Aug 2024           Added top 50            Slowness issue 
*/
--DECLARE
@CompanyID INT=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
	declare @UpdateDate datetime=DATEADD(day,-(365*2),getdate())

		SELECT Top 50 SM.SkillID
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
		WHERE am.AddressID is not null AND SM.SkillID NOT IN (2392,100345,83587,82739,82740,82643,127035)
		and cm.ProfileUpdatedOn>=@UpdateDate 
		AND CM.CompanyID=@CompanyID
		GROUP BY SM.SkillName,SM.SkillID 
		order by count(0)desc
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO



CREATE FUNCTION [dbo].[Udf_GetCandidateProfileProgress]
  /*
    CREATED BY	 : SANDIP PATEL
    CREATED ON	 : 02/14/2019
    DESC			 : Get the Candidate profile progress
 */
 (
    @CandidateID INT  = 0
 )
 RETURNS INT 
 AS
 BEGIN

 DECLARE @ProfileProgress INT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateMaster WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 15;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateProfileImage WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 10;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM SubmissionResume WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID AND IsActive = 1
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 25;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateResume SR WITH (NOLOCK)
                      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = SR.ResumeID
                      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
                      INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 25;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidateResume SR WITH (NOLOCK)
                      INNER JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = SR.ResumeID
                      INNER JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
                 WHERE CandidateID = @CandidateID
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 15;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM CandidatePastEmployment WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID and IsActive = 0
             )
                 BEGIN
                     SET @ProfileProgress = @ProfileProgress + 10;
                 END;

	   RETURN @ProfileProgress;
 END

GO


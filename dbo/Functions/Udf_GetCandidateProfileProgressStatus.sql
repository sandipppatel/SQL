CREATE FUNCTION [dbo].[Udf_GetCandidateProfileProgressStatus]
  
/*
    CREATED BY	 : SANDIP PATEL
    CREATED ON	 : 10/28/2020
    DESC		 : Get the Candidate profile progress
    Passing Below @ProgressNo and then getting bit value for considering pending status.
		  1.            Register - 10
		  2.            Profile Pic - 5
		  3.            Resume - 25
		  4.            Skill - 15
		  5.            Accommodation - 10
		  6.            Experience - 15
		  7.            Education - 10
		  8.            More info - 10 ( Total Expr, US Expr, exp details, Min sal , Max salry )
    Below Status
		  IsProfilePicAdded
		  IsResumeAdded
		  IsSkillAdded
		  IsAccommodationAdded
		  IsExperienceAdded
		  IsEducationAdded
		  IsMoreInfoAdded


 */

(
@CandidateID INT = 0,
@ProgressNo INT = 0
 )
RETURNS INT
AS
     BEGIN
         DECLARE @ProfileProgress INT= 0;

	    --- Candidate Profile Image 
         IF EXISTS
         (
             SELECT 1
             FROM CandidateProfileImage WITH (NOLOCK)
             WHERE CandidateID = @CandidateID
         )  AND @ProgressNo = 2 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1; 
             END
		   ELSE IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;
 
	    --- Candidate Resume
         IF EXISTS
         (
             SELECT 1
             FROM SubmissionResume WITH (NOLOCK)
             WHERE CandidateID = @CandidateID
                   AND IsActive = 1
         )  AND @ProgressNo = 3 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;

	    --- Candidate Skill
         IF EXISTS
         (
             SELECT 1
             FROM CandidateResume SR WITH (NOLOCK)
                  INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = SR.ResumeID
                  INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
                  INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
             WHERE CandidateID = @CandidateID
         ) AND @ProgressNo = 4 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;

	    --- Candidate Accommodation
	    IF (
		   Select SUM(CASE WHEN CQM.CandidateQuestionID is not null then 1 else 0 end) - SUM(CASE WHEN CQT.CandidateQuestionTxnID is not null then 1 else 0 end)  from CandidateQuestionCategoryMaster CQCM WITH(NOLOCK)
inner join CandidateQuestionMaster CQM WITH(NOLOCK) ON CQCM.CandidateQuestionCategoryID = CQM.CandidateQuestionCategoryID
LEFT JOIN CandidateQuestionTxn CQT WITH(NOLOCK) ON CQT.CandidateQuestionID = CQM.CandidateQuestionID
AND CQT.CandidateID = @CandidateID
		  ) = 0 AND @ProgressNo = 5 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;

	    --- Candidate Experience
         IF EXISTS
         (
             SELECT 1
             FROM CandidatePastEmployment WITH (NOLOCK)
             WHERE CandidateID = @CandidateID and IsActive = 1
         )AND @ProgressNo = 6 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;

	    --- Candidate Education 
         IF EXISTS
         (
             SELECT 1
             FROM CandidateResume CR WITH (NOLOCK)
                  INNER JOIN ResumeEducation RE WITH (NOLOCK) ON CR.ResumeID = RE.ResumeID
             WHERE CandidateID = @CandidateID AND RE.IsActive = 1
         )AND @ProgressNo = 7 AND @ProfileProgress = 0
            BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;
		   
	   --- Candidate More info 
	   IF EXISTS
         (
             SELECT 1
             FROM CandidateResume SR WITH (NOLOCK)
                  INNER JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = SR.ResumeID
                  INNER JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
             WHERE CandidateID = @CandidateID
         ) AND 
	    EXISTS(
	     SELECT 1
             FROM CandidateSalary CS WITH (NOLOCK)
             WHERE CandidateID = @CandidateID
	    )AND @ProgressNo = 8 AND @ProfileProgress = 0
             BEGIN
			 SET @ProfileProgress = 1;
             END
		   ELSE  IF @ProfileProgress = 0
		   BEGIN
			 SET @ProfileProgress = 0;
		   END;


         RETURN @ProfileProgress;
     END;

GO


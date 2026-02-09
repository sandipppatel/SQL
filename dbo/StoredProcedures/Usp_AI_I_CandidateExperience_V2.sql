


CREATE PROCEDURE [Usp_AI_I_CandidateExperience_V2]  
 -- =============================================  
 -- Author      : Sunil Jadhav.  
 -- Create date : 21-01-2025  
 -- Description : Candidate Experience store in Table.  
 -- Parameters  : Exec [dbo].[Usp_AI_I_CandidateExperience_V2] 
 --Change History   
 --Sr.No   Name            Date              Reason                  Change  
 -- =============================================  
 @CandidateID INT = 0    
  ,@Experience CandidateExperienceType READONLY 
AS  
BEGIN  
----select 1
 BEGIN TRY  
  SET NOCOUNT ON;  

  DECLARE @CompanyID INT =(SELECT CompanyID FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID =@candidateID  )

	  UPDATE CandidateExperience 
	  SET TimePeriod = E.DatesofEmployment,
			YearsOfExperience = E.Experience,
			 Location = E.LocationofEmployment,
			 SkillsID = E.SkillUsed
	   FROM @Experience E WHERE CandidateExperience.CandidateID = @CandidateID 
				and CandidateExperience.JobTitle =E.JobTitle 
				and CandidateExperience.Organization =E.CompanyName
     

	 INSERT INTO CandidateExperience(CandidateID,
			 TimePeriod,
			 YearsOfExperience,
			 JobTitle,
			 Organization,
			 Location,
			 SkillsID,
			 ExperienceType)  
	  SELECT @CandidateID,
			 E.DatesofEmployment ,		 
			 E.Experience ,
			 E.JobTitle,
			 E.CompanyName,
			 --E.Industry,
			 E.LocationofEmployment,
			 E.SkillUsed,  
			 --E.Responsibilities 
			 NULL
			 FROM @Experience E
			 Left Join CandidateExperience CE WITH(NOLOCK) 
				ON CE.CandidateID = @CandidateID
					AND CE.JobTitle =E.JobTitle 
					AND CE.Organization =E.CompanyName
			WHERE CE.Organization IS NULL and CE.JobTitle IS NULL and CE.CandidateID IS NULL

IF NOT EXISTS   (SELECT 1 FROM CandidatePastEmployment CPE WITH(NOLOCK)
                 INNER JOIN @Experience E  ON CPE.CandidateID = E.CandidateID
					AND CPE.JobTitle =E.JobTitle  
					AND CPE.EmployerName =E.CompanyName 
					WHERE CPE.CandidateID =@CandidateID)
BEGIN
		 INSERT INTO CandidatePastEmployment( EmployerName
                                  ,StartDate
                                  ,EndDate
                                  ,Comments
                                  ,Location
                                  ,CandidateID
                                  ,CompanyID
                                  ,JobTitle
                                  ,IsActive
                                  ,PastEmploymentDescription
                                  ,JobSatisfactionRating
                                  ,ChallengesInJob
                                  ,CandidateDescription
                                  ,AdditionalJobComment
                                  ,IsCurrentlyWorkingHere
                                  ,AchievementInJob
                                  ,CareerBreakTypeID
                                  ,IsWorkRemotely
                                  ,YearsOfExperience
                                  ,SkillsID
                                  ,ExperienceType
                                  ,LinkID)

           SELECT 
           E.CompanyName,  
           E.StartDate ,	
		   E.EndDate,
		   NULL,
		   E.LocationofEmployment,
		   @CandidateID,
		   @CompanyID,
		   E.JobTitle,
		   1,
		   E.Responsibilities,
		   NULL,
		   NULL,
		   NULL,
		   NULL,
		   E.IsCurrentlyWorkingHere,
		   NULL,
		   NULL,
		   NULL,
           E.Experience ,
           E.SkillUsed,
		   'Work',
		   NULL
		   FROM @Experience E
		   Left Join CandidateExperience CE WITH(NOLOCK) ON CE.CandidateID = @CandidateID
					AND CE.JobTitle =E.JobTitle 
					AND CE.Organization =E.CompanyName

	
 END
 ELSE 
 BEGIN
    UPDATE CandidatePastEmployment 
	     SET StartDate = E.StartDate,
			 EndDate = E.EndDate,
			 Location = E.LocationofEmployment,
			 PastEmploymentDescription=E.Responsibilities,
			 IsCurrentlyWorkingHere=e.IsCurrentlyWorkingHere,
			 YearsOfExperience=E.Experience,
			 SkillsID = E.SkillUsed
	      FROM @Experience E 		  
		  WHERE CandidatePastEmployment.CandidateID = @CandidateID 
				and CandidatePastEmployment.JobTitle =E.JobTitle 
				and CandidatePastEmployment.EmployerName =E.CompanyName
END

   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO


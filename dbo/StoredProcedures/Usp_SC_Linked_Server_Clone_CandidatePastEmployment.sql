  
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidatePastEmployment]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: -02 JAN 2025  
-- Description: clone the candidate data  

-- Update Date : 09 DEC 2025   - Shilpa Kulkarni
-- Added SourceHiringID new parameter
-- =============================================  
@LinkID AS UNIQUEIDENTIFIER = NULL,  
@CPE_LinkID UNIQUEIDENTIFIER = NULL,       
@CPE_EmployerName VARCHAR(500)=NULL,  
@CPE_StartDate DATETIME =NULL,  
@CPE_EndDate DATETIME =NULL,  
@CPE_Comments VARCHAR(1000)=NULL,  
@CPE_Location VARCHAR(500)=NULL,  
@CPE_JobTitle VARCHAR(500)=NULL,  
@CPE_IsActive BIT=NULL,  
@CPE_PastEmploymentDescription  VARCHAR(MAX)=NULL,  
@CPE_JobSatisfactionRating TINYINT=NULL,  
@CPE_ChallengesInJob VARCHAR(100)=NULL,  
@CPE_CandidateDescription  VARCHAR(MAX)=NULL,  
@CPE_AdditionalJobComment  VARCHAR(100)=NULL,  
@CPE_IsCurrentlyWorkingHere BIT=NULL,  
@CPE_AchievementInJob  VARCHAR(100)=NULL,  
@CPE_CareerBreakTypeText  VARCHAR(100)=NULL,  
@CPE_IsWorkRemotely BIT=NULL,  
@CPE_YearsOfExperience DECIMAL(9,2)=NULL,  
@CPE_SkillsID VARCHAR(MAX)=NULL,  
@CPE_ExperienceType VARCHAR(50)=NULL,  
@CompanyID INT =1 , 
@CPE_SourceHiringId INT =NULL
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CandidateID AS INT;  
  DECLARE @CareerBreakTypeID INT=0  
  SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID  
  SELECT @CareerBreakTypeID=CareerBreakTypeID FROM CareerBreakTypeMaster CM WITH(NOLOCK) WHERE CareerBreakTypeText=@CPE_CareerBreakTypeText  
  IF(@CareerBreakTypeID=0)  
   BEGIN  
    SET @CareerBreakTypeID=NULL  
   END  
  
IF(@CandidateID>0)    
   BEGIN    
    IF (@CPE_LinkID IS NOT NULL)    
     BEGIN    
      IF NOT EXISTS (SELECT TOP 1 1    
       FROM CandidatePastEmployment WITH (NOLOCK)    
       WHERE LinkID = @CPE_LinkID AND CandidateID=@CandidateID )    
       BEGIN    
        INSERT INTO CandidatePastEmployment (EmployerName,  
   StartDate,  
   EndDate,  
   Comments,  
   Location,     
   JobTitle,  
   IsActive,  
   PastEmploymentDescription,  
   JobSatisfactionRating,  
   ChallengesInJob,  
   CandidateDescription,  
   AdditionalJobComment,  
   IsCurrentlyWorkingHere,  
   AchievementInJob,  
   CareerBreakTypeID,  
   IsWorkRemotely,  
   YearsOfExperience,  
   SkillsID,  
   ExperienceType,  
   LinkID,  
   CandidateID,  
   CompanyID,
   SourceHiringId)    
        VALUES (@CPE_EmployerName,  
   @CPE_StartDate,  
   @CPE_EndDate,  
   @CPE_Comments,  
   @CPE_Location,  
   @CPE_JobTitle,  
   @CPE_IsActive,  
   @CPE_PastEmploymentDescription,  
   @CPE_JobSatisfactionRating,  
   @CPE_ChallengesInJob,  
   @CPE_CandidateDescription,  
   @CPE_AdditionalJobComment,  
   @CPE_IsCurrentlyWorkingHere,  
   @CPE_AchievementInJob,  
   @CareerBreakTypeID,  
   @CPE_IsWorkRemotely ,  
   @CPE_YearsOfExperience,  
   @CPE_SkillsID ,  
   @CPE_ExperienceType,  
   @CPE_LinkID,  
   @CandidateID,  
   @CompanyID,
   @CPE_SourceHiringId);    
       END;    
      ELSE         
       BEGIN    
        UPDATE CandidatePastEmployment    
   SET EmployerName=@CPE_EmployerName,  
   StartDate=@CPE_StartDate,  
   EndDate=@CPE_EndDate,  
   Comments=@CPE_Comments,  
   Location=@CPE_Location,     
   JobTitle=@CPE_JobTitle,  
   IsActive=@CPE_IsActive,  
   PastEmploymentDescription=@CPE_PastEmploymentDescription,  
   JobSatisfactionRating=@CPE_JobSatisfactionRating,  
   ChallengesInJob=@CPE_ChallengesInJob,  
   CandidateDescription=@CPE_CandidateDescription,  
   AdditionalJobComment=@CPE_AdditionalJobComment,  
   IsCurrentlyWorkingHere=@CPE_IsCurrentlyWorkingHere,  
   AchievementInJob=@CPE_AchievementInJob,  
   CareerBreakTypeID=@CareerBreakTypeID,  
   IsWorkRemotely=@CPE_IsWorkRemotely,  
   YearsOfExperience=@CPE_YearsOfExperience,  
   SkillsID=@CPE_SkillsID,  
   ExperienceType=@CPE_ExperienceType ,
   SourceHiringId  =  @CPE_SourceHiringId 
        WHERE LinkID = @CPE_LinkID  AND CandidateID=@CandidateID   
       END;    
     END;    
   END      
   
 END TRY  
 BEGIN CATCH    
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO


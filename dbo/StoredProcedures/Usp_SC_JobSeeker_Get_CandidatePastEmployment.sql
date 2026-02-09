    
CREATE   PROCEDURE  [Usp_SC_JobSeeker_Get_CandidatePastEmployment]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 16 SEPT 2022    
-- Description : Get  candidate past employment     

---Updation By   - Ahishek Thakur on 8-Aug-2025  added SourceHiringID     

-- =============================================    
@CandidatePastEmploymentID INT=0    
AS    
BEGIN    
 SET NOCOUNT ON;        
    BEGIN TRY      
      
  SELECT CPE.CandidatePastEmploymentID    
   ,CPE.EmployerName    
   ,CPE.StartDate    
   ,CPE.EndDate    
   ,CPE.Comments    
   ,CPE.Location    
   ,CPE.CandidateID    
   ,CPE.CompanyID    
   ,CPE.IsActive    
   ,CPE.JobTitle    
   ,CPE.JobSatisfactionRating    
   ,CPE.AchievementInJob    
   ,CPE.ChallengesInJob    
   ,CPE.AdditionalJobComment    
   ,CPE.IsCurrentlyWorkingHere    
   ,CPE.CandidateDescription    
   ,CPE.PastEmploymentDescription    
   ,CPE.CareerBreakTypeID  
   ,CPE.SourceHiringID  
   ,CBTM.CareerBreakTypeText    
   ,ISNULL(CPE.IsWorkRemotely, 0) AS IsWorkRemotely    
  FROM  CandidatePastEmployment CPE WITH(NOLOCK)    
   LEFT JOIN CareerBreakTypeMaster CBTM WITH(NOLOCK)    
    ON CBTM.CareerBreakTypeID=CPE.CareerBreakTypeID    
   WHERE CPE.CandidatePastEmploymentID=@CandidatePastEmploymentID    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH;    
    SET NOCOUNT OFF;    
END;

GO


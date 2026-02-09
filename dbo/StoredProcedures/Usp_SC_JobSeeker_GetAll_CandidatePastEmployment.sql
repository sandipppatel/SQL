  
CREATE   PROCEDURE [dbo].[Usp_SC_JobSeeker_GetAll_CandidatePastEmployment]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 16 SEPT 2022    
-- Description : Get  candidate past employment     
-- Update History : Sort result by Start date in descending order     
--                  by Aravindhan on 27-Dec-2023    
-- =============================================    
@CandidateID INT=0    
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
   ,CPE.SourceHiringID
   ,CPE.CandidateDescription    
   ,CPE.PastEmploymentDescription    
   ,CPE.CareerBreakTypeID    
   ,CBTM.CareerBreakTypeText    
   ,ISNULL(CPE.IsWorkRemotely, 0) AS IsWorkRemotely    
  FROM  CandidatePastEmployment CPE WITH(NOLOCK)    
   LEFT JOIN CareerBreakTypeMaster CBTM WITH(NOLOCK)    
    ON CBTM.CareerBreakTypeID=CPE.CareerBreakTypeID    
   WHERE CPE.CandidateID=@CandidateID    
   ORDER BY StartDate DESC    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH;    
    SET NOCOUNT OFF;    
END;

GO


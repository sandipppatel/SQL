      
CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAllJobs_WorkExperience]              
-- =============================================                    
-- Author  : Haresh Kyada                    
-- Create date : 07 NOV 2025                    
-- Description : Get all work experience with count for Candidate Search jobs                    
AS              
BEGIN              
 BEGIN TRY              
  SET NOCOUNT ON;              
              
  SELECT ExperienceName AS Label, ExperienceID as Id from ExperienceLevelMaster WITH(NOLOCK)
  Order By ExperienceID ASC
         
  SET NOCOUNT OFF;              
 END TRY              
 BEGIN CATCH              
  EXEC uspErrorHandling;              
 END CATCH;              
END

GO


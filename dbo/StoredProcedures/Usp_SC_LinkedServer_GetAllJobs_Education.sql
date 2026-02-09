CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAllJobs_Education]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 07 NOV 2025    
-- Description : Get all Educations with Search jobs    
-- EXEC Usp_SC_LinkedServer_GetAllJobs_Education   
  
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
         
     SELECT 
		[Label]=ISNULL(HighestDegree,'Others')        
		,Id=HighestDegreeID  FROM HighestDegreeMaster WITH(NOLOCK)
	WHERE IsSearchable=1 ORDER    by SortOrder ASC
 SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO


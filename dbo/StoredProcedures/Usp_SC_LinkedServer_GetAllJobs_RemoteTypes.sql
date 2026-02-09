CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAllJobs_RemoteTypes]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 07 NOV 2025    
-- Description : Get all RemoteTypes with Search jobs    
-- EXEC Usp_SC_LinkedServer_GetAllJobs_RemoteType   
  
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
         
       
 SELECT         
    [Label]=ISNULL(ROT.DisplayCaption,'Others')        
    ,Id=RemoteOptionTypeID        
   FROM RemoteOptionTypeMaster ROT WITH(NOLOCK)       
 SET NOCOUNT OFF;    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END

GO


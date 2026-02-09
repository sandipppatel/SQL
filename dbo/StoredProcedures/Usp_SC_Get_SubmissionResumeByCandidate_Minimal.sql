CREATE PROCEDURE [dbo].[Usp_SC_Get_SubmissionResumeByCandidate_Minimal]     
/*    
Author  : Suchit Khunt | Haresh Kyada    
Created ON. : 16-09-2025  
Description : Get minimal data for resume  
*/     
 @CandidateID INT = 0    
AS    
BEGIN    
  BEGIN TRY    
    SET NOCOUNT ON      
  SELECT     
   ResumeID,    
   CandidateID,    
   [FileName],    
   FileExtension,    
   FileType,     
   CreatedBy,    
   CreatedDate,    
   ModifiedBy,    
   ModifiedDate    
  FROM [dbo].SubmissionResume   With (NOLOCK) 
  WHERE CandidateID = @CandidateID    
 SET NOCOUNT OFF    
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


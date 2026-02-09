      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_SubmissionResumeByCandidate]      
-- =============================================      
-- Author:  Suchit Khunt  
-- Create date: 11-06-2025  
-- Description: Get Submission Resume By CandidateID      
-- EXEC Usp_SC_GetAll_SubmissionResumeByCandidate 110,5158      
-- =============================================           
@CandidateID AS INT = 0      
AS      
BEGIN      
SET NOCOUNT ON;      
 BEGIN TRY         
  SELECT SR.ResumeID      
     ,SR.CandidateID      
     ,SR.FileName      
     ,SR.FileExtension      
     ,SR.FileType      
     ,SR.FileContent      
     ,UM.DisplayUserName AS CreatedBy      
     ,SR.CreatedDate      
     ,SR.ModifiedBy      
     ,SR.ModifiedDate      
     ,SR.CompanyID      
     ,SR.IsActive      
  FROM [dbo].SubmissionResume SR WITH (NOLOCK)          
  INNER JOIN Usermaster UM WITH (NOLOCK) ON UM.UserID = SR.CreatedBy      
  WHERE   SR.CandidateID = @CandidateID      
 END TRY      
 BEGIN CATCH       
     EXEC uspErrorHandling;      
 END CATCH;      
SET NOCOUNT OFF;      
END

GO


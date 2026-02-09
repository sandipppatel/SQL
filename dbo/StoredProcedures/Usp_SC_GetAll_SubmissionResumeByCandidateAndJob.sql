    
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_SubmissionResumeByCandidateAndJob]    
-- =============================================    
-- Author:  Suchit Khunt
-- Create date: 11-06-2025
-- Description: Get Submission Resume By CandidateID    
-- EXEC Usp_SC_GetAll_SubmissionResumeByCandidateAndJob 2788823, 129126    
-- =============================================         
@CandidateID AS INT = 0,
@RequirementID AS INT = 0
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
  
SELECT   SR.ResumeID    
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
  INNER JOIN SelectionResumeTxn SRT WITH (NOLOCK) on SRT.ResumeID = SR.ResumeID
  INNER JOIN Selection S WITH (NOLOCK) on SRT.SelectionID = S.SelectionID
  WHERE  S.CandidateID = @CandidateID  AND S.RequirementID = @RequirementID;  

   
 END TRY    
 BEGIN CATCH     
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO


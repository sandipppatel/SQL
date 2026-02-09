  
CREATE PROCEDURE [Usp_SC_Get_ResumeByCandidateID]  
-- =============================================  
-- Author:  Aravindhan R  
-- Create date: 13-June-2022  
-- Description: Get candidateNotes By CandidateID  
-- EXEC Usp_SC_Get_ResumeByCandidateID 110,5158  
-- =============================================   
@ClientID AS INT = 0,  
@CandidateID AS INT = 0  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY  
 --SELECT @ClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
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
  INNER JOIN ClientUserTxn CUT WITH (NOLOCK) ON CUT.UserID = SR.CreatedBy  
  INNER JOIN Usermaster UM WITH (NOLOCK) ON UM.UserID = SR.CreatedBy  
  WHERE  CUT.ClientID = @ClientID AND SR.CandidateID = @CandidateID  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO


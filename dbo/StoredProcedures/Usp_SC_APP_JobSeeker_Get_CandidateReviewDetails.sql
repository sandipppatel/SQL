
CREATE PROCEDURE [Usp_SC_APP_JobSeeker_Get_CandidateReviewDetails]  
-- =============================================  
-- Author:  Toseef  
-- Create date: 22 Jan 2024  
-- Description: Get Candidate Details for Review  
-- EXEC Usp_SC_APP_JobSeeker_Get_CandidateReviewDetails 8898  
-- =============================================  
@CandidateID INT=0  
AS  
BEGIN  
    SET NOCOUNT ON;  
    BEGIN TRY    
    IF EXISTS (SELECT TOP 1   CandidateID  FROM CandidateMaster WITH(NOLOCK)   WHERE CandidateID = @CandidateID)  

        BEGIN  
        Exec Usp_SC_JobSeeker_Get_BasicInformation  @CandidateID  
  
        Exec Usp_SC_JobSeeker_Get_ResumeSummary  @CandidateID  
  
        Exec Usp_SC_JobSeeker_Get_AllSkill  @CandidateID  
  
        Exec Usp_SC_JobSeeker_GetAll_CandidateEducationTxn @CandidateID  
  
        Exec Usp_SC_JobSeeker_GetAll_CandidatePastEmployment @CandidateID  
  
        Exec Usp_SC_JobSeeker_GetAll_CandidateMiscellaneousLinksTxn @CandidateID  
    END  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.Usperrorhandling;  
        SELECT *  
    FROM dbo.UDF_GetSPStatusAndMessage(0, 15)   
    END CATCH;  
    SET NOCOUNT OFF;  
END

GO


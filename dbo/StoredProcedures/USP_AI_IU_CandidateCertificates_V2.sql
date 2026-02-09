  
create PROCEDURE[USP_AI_IU_CandidateCertificates_V2]   
/*--=====================================================  
--Author     : Sunil Jadhav  
--Created ON : 04 August 2022  
--Description : Insert into Candidate Certificates  
--Parameters : ----------------------  
--======================================================  
--Change History  
--Sr,No         Name                   Date     CAB ID/Reason                    Changes   
*/  
@CandidateID       INT  = 0,  
@CandidateCertificates CandidateCertificatesType READONLY   
  
AS  
   BEGIN TRY  
    BEGIN   
     SET NOCOUNT ON;  
  
   DECLARE @ExperiencesID INT = 0 ,  
    @CompanyID     INT = 1  
  
  
   SELECT @ExperiencesID = (SELECT TOP 1 CPE.ExperiencesID FROM CandidateProfessionalExperienceDetails CPE WITH(NOLOCK)  
          JOIN ResumeExperiences RE WITH(NOLOCK) on RE.ExperiencesID = CPE.ExperiencesID  
          JOIN CandidateResume CR WITH(NOLOCK) on CR.ResumeID = RE.ResumeID  
          Where CR.CandidateID = @CandidateID)  
  
     
   IF NOT EXISTS(SELECT 1 FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID )  
    BEGIN  
     INSERT INTO CandidateAwardsAndCertificatesTxn(  
                CandidateID ,       
                CertificateName,    
                IssueDate ,     
                CompanyID          
                )  
    SELECT @CandidateID,  
          CertificateName,  
       CAST (IssueDate AS DATE),  
       @CompanyID  
       FROM @CandidateCertificates   
        
     END  
   
   SET NOCOUNT OFF;  
    END  
   END TRY  
    
       BEGIN CATCH  
      EXEC uspErrorHandling  
END CATCH;

GO


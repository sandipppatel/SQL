CREATE PROCEDURE [USP_AI_IU_CandidateCertificates] 
--=====================================================
--Author	    : Sunil Jadhav
--Created ON	: 04 August 2022
--Description	: Insert into Candidate Certificates
--Parameters	: ----------------------
--======================================================
--DECLARE
/*
--Change History
--Sr,No         Name                   Date					CAB ID/Reason																				Changes 
    1       Anugrah Shrivastava   22 August 2023			Added UPDATE query														Will update only those parameters which are passed
	2)     Sunil Jadhav           26 Nov 2023				Updated logic To tunne the performance									to avoid unnessesory reads in where condition
	3     Anugrah Shrivastava	  4 Feb 2024				Certifiation details were not getting updated 							Added query to Insert/Update Certifcation in CandidateProfessionalExperienceDetails   
*/
@CandidateID       INT  = 0,
@CertificateName   VARCHAR (500) = NULL,
@InstituteName     VARCHAR (255) = NULL,
@StartDate         VARCHAR (50 ) = NULL,
@EndDate           VARCHAR (50) = NULL ,
@CompanyID		   INT = 1
AS
  	BEGIN TRY
  		BEGIN 
  			SET NOCOUNT ON;

			DECLARE @ExperiencesID INT = 0 
			IF @CertificateName = ''
			BEGIN
				SET @CertificateName = NULL;
			END
			SELECT @ExperiencesID = (SELECT TOP 1 CPE.ExperiencesID FROM CandidateProfessionalExperienceDetails CPE WITH(NOLOCK)
										JOIN ResumeExperiences RE WITH(NOLOCK) on RE.ExperiencesID = CPE.ExperiencesID
										JOIN CandidateResume CR WITH(NOLOCK) on CR.ResumeID = RE.ResumeID
										Where CR.CandidateID = @CandidateID)
			IF (@ExperiencesID > 0 and @CertificateName is not null )
			BEGIN
				 UPDATE CandidateProfessionalExperienceDetails
						SET Certification = CASE 
												WHEN Certification NOT LIKE '%' + @CertificateName + '%' 
												THEN Certification + @CertificateName + CHAR(13) + CHAR(10)
												ELSE Certification
											 END
						WHERE ExperiencesID = @ExperiencesID
			
			
			IF NOT EXISTS(SELECT 1 FROM CandidateAwardsAndCertificatesTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND CertificateName = @CertificateName)
				BEGIN
					INSERT INTO CandidateAwardsAndCertificatesTxn(
													   CandidateID ,     
													   CertificateName,  
													   IssueDate ,   
													   CompanyID        
													   )
												VALUES (
														@CandidateID,      
														@CertificateName  ,
														@StartDate,        
														@CompanyID  
														)
      
				 END
				 ELSE
				 BEGIN
					UPDATE CandidateAwardsAndCertificatesTxn
					SET IssueDate = ISNULL(@StartDate, IssueDate)
					WHERE CandidateID = @CandidateID
				 END

			END		
			SET NOCOUNT OFF;
  		END
  	END TRY
  
  	    BEGIN CATCH
  		  EXEC uspErrorHandling
       END CATCH;

GO


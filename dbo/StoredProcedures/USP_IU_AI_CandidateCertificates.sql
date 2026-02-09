CREATE PROCEDURE [USP_IU_AI_CandidateCertificates] 
--=====================================================
--Author	    : Sunil Jadhav
--Created ON	: 04 August 2022
--Description	: Insert into Candidate Certificates
--Parameters	: ----------------------
--======================================================
--DECLARE
@CandidateID       INT  ,
@CertificateName   VARCHAR (500),
@InstituteName     VARCHAR (255),
@StartDate         VARCHAR (50 ),
@EndDate           VARCHAR (50) 
AS
  	BEGIN TRY
  		BEGIN
  			SET NOCOUNT ON;

			INSERT INTO AiCandidateCertificates(
			                                   CandidateID ,     
											   CertificateName,  
											   InstituteName ,   
											   StartDate  ,      
											   EndDate          
			                                   )
										VALUES (
										        @CandidateID,      
												@CertificateName  ,
												@InstituteName ,   
												@StartDate,        
												@EndDate  
												)
												
              SET NOCOUNT OFF;
  		END
  	END TRY
  
  	    BEGIN CATCH
  		  EXEC uspErrorHandling
       END CATCH;

GO


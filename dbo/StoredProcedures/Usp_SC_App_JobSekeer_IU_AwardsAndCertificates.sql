


CREATE PROCEDURE [Usp_SC_App_JobSekeer_IU_AwardsAndCertificates]
	
/*====================================================
Author		: Toseef Khilji
Created On	: 30/11/2023
Description	: Save Certificate/Award document
Parameters	:
			EXEC  [dbo].[Usp_SC_App_JobSekeer_IU_AwardsAndCertificates]
*/

@CandidateAwardsAndCertificatesTxnID INT=0,
@CandidateID INT=0,
@CertificateName VARCHAR(200)=NULL,
@IssueDate DATETIME= NULL,
@CompanyID INT=1,
@MediaName     VARCHAR(300)   = NULL, --@MediaName
@FileExtension VARCHAR(10)    = NULL,
@MediaType     VARCHAR(255)   = NULL, --@MediaType
@MediaContent  VARBINARY(MAX) = NULL --@MediaContent
AS
     BEGIN
         BEGIN TRY
            EXEC [Usp_SC_JobSeeker_IU_AwardsAndCertificates]
            @CandidateAwardsAndCertificatesTxnID = @CandidateAwardsAndCertificatesTxnID,
            @CandidateID = @CandidateID,
            @CertificateName = @CertificateName,
            @IssueDate = @IssueDate,
            @FileDocument = @MediaContent,
            @FileType = @MediaType,
            @FileExtension = @FileExtension,
            @FileName = @MediaName,
            @CompanyID = 1
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
         END CATCH;
     END;

GO


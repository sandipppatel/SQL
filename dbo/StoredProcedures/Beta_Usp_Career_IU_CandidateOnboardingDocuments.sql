
CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateOnboardingDocuments]
-- =============================================
-- Author		: Vaibhavi Raval
-- Create date	: 31 oct 2019
-- Description	: Insert Candidate onboarded documents
-- Parameters	: Exec [Beta_Usp_Career_IU_CandidateOnboardingDocuments]
-- =============================================
-----DECLARE
@CandidateID        INT            = 0,
@HiringDocumentName VARCHAR(300)   = NULL, --'MediaName -  test', 
@DocumentExtension  VARCHAR(10)    = NULL, --'.pdf',
@DocumentType       VARCHAR(255)   = NULL, --'Application/pdf', --@MediaType
@HiringDocument     VARBINARY(MAX) = NULL, --CAST(' ' as VARBINARY(max))--@MediaContent
@IsFromCandidate    BIT            = 0,
@ContractTypeID     INT            = 0,
@EmploymentOATXNID  INT            = 0,
@ClientID           INT            = 0,
@RequirementID      INT            = 0
AS
     BEGIN
         BEGIN TRY
             DECLARE @CreatedBy INT=
             (
                 SELECT UserID
                 FROM UserMaster WITH (NOLOCK)
                 WHERE DisplayUserName = 'RTN'
             );
             IF @RequirementID > 0
                AND @CandidateID > 0
                 BEGIN
                     EXEC Beta_Usp_Get_EmploymentOATXNID
                          @CandidateID,
                          @RequirementID,
                          @EmploymentOATXNID OUTPUT;
                 END;
             SET NOCOUNT ON;
             IF(@CandidateID > 0
                AND @HiringDocument IS NOT NULL
                AND @ClientID > 0
                AND @EmploymentOATXNID > 0
                AND @ContractTypeID > 0)
                 BEGIN
                     BEGIN TRAN;
                     INSERT INTO [dbo].ClientHiringDocument
                     (ClientID,
                      ContractTypeID,
                      IsDocumentVerified,
                      HiringDocumentName,
                      HiringDocument,
                      HiringDocumentLabel,
                      DocumentExtension,
                      DocumentType,
                      ClientDocumentOnContractID,
                      EmploymentOATXNID,
                      CreatedBy,
                      CompanyID,
                      IsFromCandidate
                     )
                            SELECT @ClientID,
                                   @ContractTypeID,
                                   0,
                                   @HiringDocumentName,
                                   @HiringDocument,
                                   @HiringDocumentName,
                                   @DocumentExtension,
                                   @DocumentType,
                                   NULL,
                                   @EmploymentOATXNID,
                                   @CreatedBy,
                                   CM.CompanyID,
                                   @IsFromCandidate
                            FROM CandidateMaster CM WITH (NOLOCK)
                            WHERE Cm.CandidateID = @CandidateID;
                     COMMIT TRAN;
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 229);
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRAN;
                 END;
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
         END CATCH;
     END;

GO


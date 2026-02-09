CREATE PROCEDURE [Beta_usp_U_Docusign_Documemnt_Download]
-- =============================================
-- Author		    : Haresh Kyada
-- Create date	:	: 08/15/2021
-- Description	    : update status after document dowload from docusign
-- =============================================
@CandidateID INT = 0,
@RequirementID INT=0,
@EnvelopeID VARCHAR(255)=NULL,
@CompanyID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             UPDATE DocuSignClientTxn SET IsDocumentDownload=1
                 WHERE EnvelopeId=@EnvelopeID
                    AND ClientUserID=@CandidateID                            
					AND RequirementID=@RequirementID
					AND ISNULL(IsDocumentDownload,0)=0
				SELECT @CandidateID           
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;            
         END CATCH;
     END;

GO


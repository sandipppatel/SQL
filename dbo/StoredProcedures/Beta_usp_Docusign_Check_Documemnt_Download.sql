
CREATE PROCEDURE [Beta_usp_Docusign_Check_Documemnt_Download]
-- =============================================
-- Author		    : Haresh Kyada
-- Create date	:	: 08/15/2021
-- Description	    : check the document is download into sourcepros from docusign
-- =============================================
@CandidateID INT = 0,
@RequirementID INT=0,
@EnvelopeID VARCHAR(255)=NULL,
@CompanyID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF EXISTS( SELECT 1  FROM [dbo].[DocuSignClientTxn] WITH (NOLOCK)
                 WHERE EnvelopeId=@EnvelopeID
                    AND ClientUserID=@CandidateID                            
					AND RequirementID=@RequirementID
					AND IsDocumentDownload=1
             )
                 BEGIN
                     SELECT 1 as DocumentDownload
                 END;
             ELSE
                 BEGIN
                     SELECT 0 as DocumentDownload
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;            
         END CATCH;
     END;

GO



CREATE PROCEDURE [Beta_Usp_Career_DocuSign_GetAllCandidateEnvelops]
-- =============================================
-- Author		    : Vaibhavi Raval
-- Create date	:	 15 March 2019
-- Description	    : Get all envelops from given a candidate.
-- Parameters	    : EXEC [Beta_Usp_Career_DocuSign_GetAllCandidateEnvelops] @CandidateID=1
-- =============================================
@CandidateID INT = 0,
@CompanyID INT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF EXISTS
             (
                 SELECT 1
                 FROM [dbo].[DocuSignClientTxn] WITH (NOLOCK)
                 WHERE EnvelopeId IS NOT NULL
                       AND EnvelopeId <> ''
                       AND ((@CandidateID <> 0
                            AND ClientUserID = @CandidateID)
                       OR (@CandidateID = 0
                           AND 1 = 1))
				   AND CompanyID  = @CompanyID 
             )
                 BEGIN
                     SELECT DCT.ClientUserID,
                            DCT.EnvelopeId,
                            DCT.Name,
                            DCT.Email,
                            DCT.RequirementID,
					   ISNULL(DCT.EnvelopeSubject,'Please DocuSign : ' + DCT.Name) As envelopeSubject,
					   DEST.LastUpdatedDate AS envelopeTime,
					   DCT.DocuSignId
                     FROM [dbo].[DocuSignClientTxn] DCT WITH (NOLOCK)
				 LEFT JOIN DocuSignEnvelopeStatusTxn DEST ON DCT.DocuSignId = DEST.DocuSignId
                     WHERE EnvelopeId IS NOT NULL
                           AND EnvelopeId <> ''
                           AND ((@CandidateID <> 0
                                 AND ClientUserID = @CandidateID)
                                OR (@CandidateID = 0
                                    AND 1 = 1)) AND IsActive = 1
                            AND RequirementID is not null
					  AND CompanyID  = @CompanyID AND ExpiryDate >= GETDATE();
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 207);
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
             SELECT *
             FROM DBO.UDF_GetSPStatusAndMessage(0, 15);
         END CATCH;
     END;

GO


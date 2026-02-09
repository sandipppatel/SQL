CREATE PROCEDURE [usp_GetAll_DocuSign_CandidateEnvelops]
-- =============================================
-- Author		    : Sandip Patel
-- Create date	: 13-Nov-2018
-- Description	    : Get all envelops from given a candidate.
-- Parameters	    :EXEC [usp_GetAll_DocuSign_CandidateEnvelops] @CandidateID = 1242682
-- =============================================
@CandidateID INT = 0,
@RequirementID INT = 0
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
                       AND (@CandidateID <> 0
                            AND ClientUserID = @CandidateID)
                       OR (@CandidateID = 0
                           AND 1 = 1)
             )
                 BEGIN
				    IF (@RequirementID > 0)
					 BEGIN
					    SELECT ClientUserID,
								EnvelopeId,
								Name,
								Email,
								RequirementID
						 FROM [dbo].[DocuSignClientTxn] WITH (NOLOCK)
						 WHERE EnvelopeId IS NOT NULL
							   AND EnvelopeId <> ''
							   AND ((@CandidateID <> 0
									 AND ClientUserID = @CandidateID)
									OR (@CandidateID = 0
										AND 1 = 1))
							   AND IsActive = 1 AND RequirementID =@RequirementID
						  AND ExpiryDate >= GETDATE();
					 END
					 ELSE
					 BEGIN
						 SELECT ClientUserID,
								EnvelopeId,
								Name,
								Email,
								RequirementID
						 FROM [dbo].[DocuSignClientTxn] WITH (NOLOCK)
						 WHERE EnvelopeId IS NOT NULL
							   AND EnvelopeId <> ''
							   AND ((@CandidateID <> 0
									 AND ClientUserID = @CandidateID)
									OR (@CandidateID = 0
										AND 1 = 1))
							   AND IsActive = 1 AND RequirementID IS NOT NULL
						  AND ExpiryDate >= GETDATE();
					  END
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


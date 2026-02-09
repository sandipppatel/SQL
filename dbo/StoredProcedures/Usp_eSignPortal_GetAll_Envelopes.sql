
CREATE PROCEDURE [Usp_eSignPortal_GetAll_Envelopes]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	6 March 2019
-- Description:	Get envelopes which has expiry near by
-- Flag = 1 (Expiry) , Flag = 2 (Pending)
-- =============================================
-- Add the parameters for the stored procedure here
@Flag INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             IF @Flag = 1
                 BEGIN
                     SELECT ClientUserID,
                            Name,
                            Email,
                            EnvelopeId,
                            ExpiryDate,
                            CreatedDate
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE IsActive = 1 AND
                           EnvelopeId IS NOT NULL
                           AND EnvelopeId <> '' AND RequirementID is not null AND ExpiryDate IS NOT NULL
                           AND YEAR(CAST(CreatedDate AS DATE)) = YEAR(CAST(GETDATE() AS DATE))
                           AND IsSent = 1
                           AND ExpiryDate >= GETDATE();
                 END;
             ELSE
             IF @Flag = 2
                 BEGIN
                     SELECT ClientUserID,
                            Name,
                            Email,
                            EnvelopeId,
                            ExpiryDate,
                            CreatedDate
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE IsActive = 1
                           AND EnvelopeId IS NOT NULL
                           AND EnvelopeId <> '' AND RequirementID is not null AND ExpiryDate IS NOT NULL
                           AND YEAR(CAST(CreatedDate AS DATE)) = YEAR(CAST(GETDATE() AS DATE));
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO


CREATE PROCEDURE [Beta_Usp_Career_DocuSign_GetAllDocumentsByEnvelopId]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	16th Sept 2019
-- Description:	Get all documents with stauts by envelopeId
-- Parameters:      EXEC Beta_Usp_Career_DocuSign_GetAllDocumentsByEnvelopId @EnevelopId = 'fc74d0cb-ff52-4f7e-8a31-749456bfc0a7'
-- =============================================
-- Add the parameters for the stored procedure here
@EnevelopId VARCHAR(500) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY

	    -----  Modified by Sandip patel 20/04/2020   
             SELECT DDT.DocumentId AS documentId,
                    DDT.DocumentName AS name,
                    DDSM.StatusText AS status,
                    DSCT.EnvelopeId,
                    DSCT.EnvelopeId AS envelopeId,
                    CASE
                        WHEN DDST.DocuSignDocumentStatusId = 3
                        THEN 'true'
                        ELSE 'false'
                    END AS viewOnly,
                    DDST.DocuSignDocumentStatusId,
                    CASE
                        WHEN
             (
                 SELECT COUNT(DocuSignDocumentStatusId)
                 FROM DocuSignDocumentStatusTxn WITH (NOLOCK)
                 WHERE DocuSignDocumentStatusId NOT IN(2, 3)
                 AND EnvelopeId = DSCT.EnvelopeId
             ) = 0
                    AND
             (
                 SELECT TOP 1 DocuSignEnvelopeStatusId
                 FROM DocuSignEnvelopeStatusTxn WITH (NOLOCK)
                 WHERE DocuSignId IN
                 (
                     SELECT DocuSignId
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE EnvelopeId = @EnevelopId
                 )
                 ORDER BY 1 DESC
             ) NOT IN
             (1
             )
                        THEN 100
                        WHEN
             (
                 SELECT COUNT(DocuSignDocumentStatusId)
                 FROM DocuSignDocumentStatusTxn WITH (NOLOCK)
                 WHERE DocuSignDocumentStatusId IN(1)
                 AND EnvelopeId = DSCT.EnvelopeId
             ) > 0
             AND
             (
                 SELECT TOP 1 DocuSignEnvelopeStatusId
                 FROM DocuSignEnvelopeStatusTxn WITH (NOLOCK)
                 WHERE DocuSignId IN
                 (
                     SELECT DocuSignId
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE EnvelopeId = @EnevelopId
                 )
                 ORDER BY 1 DESC
             ) NOT IN
             (1
             )
                        THEN 100 - (100 *
                                   (
                                   (
                                       SELECT COUNT(1)
                                       FROM DocuSignDocumentStatusTxn WITH (NOLOCK)
                                       WHERE DocuSignDocumentStatusId IN(1)
                                       AND DocuSignId IN
                                       (
                                           SELECT DocuSignId
                                           FROM DocuSignClientTxn WITH (NOLOCK)
                                           WHERE EnvelopeId = @EnevelopId
                                       )
                                   )
                                   ) /
                                   (
                                       SELECT COUNT(1)
                                       FROM DocuSignDocumentStatusTxn WITH (NOLOCK)
                                       WHERE DocuSignId IN
                                       (
                                           SELECT DocuSignId
                                           FROM DocuSignClientTxn WITH (NOLOCK)
                                           WHERE EnvelopeId = @EnevelopId
                                       )
                                   ))
                        ELSE 0
                    END AS 'percentage',
             (
                 SELECT TOP 1 LOWER(DSEM.StatusText)
                 FROM DocuSignEnvelopeStatusTxn DSEST WITH (NOLOCK)
                      JOIN DocuSignEnvelopeStatusMaster DSEM WITH (NOLOCK) ON DSEST.DocuSignEnvelopeStatusId = DSEM.DocuSignEnvelopeStatusId
                                                                              AND DocuSignId IN
                 (
                     SELECT DISTINCT TOP 1 DocuSignId
                     FROM DocuSignClientTxn WITH (NOLOCK)
                     WHERE EnvelopeId = @EnevelopId
                 )
                 ORDER BY 1 DESC
             ) AS envelopeStatus,
                    ISNULL(DSCT.EnvelopeSubject, 'Please DocuSign : '+DSCT.Name) AS envelopeSubject,
                    DSCT.RequirementID,
                    DDST.LastpUdatedDate AS envelopeTime
             FROM DocuSignDocumentTxn DDT WITH (NOLOCK)
                  JOIN DocuSignDocumentStatusTxn DDST WITH (NOLOCK) ON DDT.DocuSignDocumentTxnId = DDST.DocuSignDocumentTxnId
                  JOIN DocuSignClientTxn DSCT WITH (NOLOCK) ON DSCT.DocuSignId = DDT.DocuSignId
                  JOIN DocuSignDocumentStatusMaster DDSM WITH (NOLOCK) ON DDSM.DocuSignDocumentStatusId = DDST.DocuSignDocumentStatusId
             WHERE DSCT.EnvelopeId = @EnevelopId
             GROUP BY documentId,
                      DocumentName,
                      StatusText,
                      EnvelopeId,
                      DDST.DocuSignDocumentStatusId,
                      DSCT.RequirementID,
                      EnvelopeSubject,
                      DSCT.Name,
                      DDST.LastpUdatedDate;


	    -----  Commented by Sandip patel 20/04/2020   

             --         SELECT DDT.DocumentId AS documentId,
             --                DDT.DocumentName AS name,
             --                DDSM.StatusText AS status,
             --                DSCT.EnvelopeId,
             --DSCT.EnvelopeId AS envelopeId,
             --                CASE
             --                    WHEN DDST.DocuSignDocumentStatusId = 3
             --                    THEN 'true'
             --                    ELSE 'false'
             --                END AS viewOnly,  DDST.DocuSignDocumentStatusId,                  
             ----CASE WHEN (SELECT COUNT(DocuSignDocumentStatusId) FROM DocuSignDocumentStatusTxn WHERE DocuSignDocumentStatusId NOT IN (2,3) AND EnvelopeId = DSCT.EnvelopeId) = 0 THEN 100 
             ----WHEN (SELECT COUNT(DocuSignDocumentStatusId) FROM DocuSignDocumentStatusTxn WHERE DocuSignDocumentStatusId IN (1) AND EnvelopeId = DSCT.EnvelopeId) > 0 
             ----THEN 100 - (100 * ((SELECT COUNT(1) FROM DocuSignDocumentStatusTxn WHERE DocuSignDocumentStatusId IN (1) AND DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId))) / (SELECT COUNT(1) FROM DocuSignDocumentStatusTxn WHERE DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId)))
             ----ELSE 0 END AS 'percentage',
             --CASE WHEN (SELECT COUNT(DocuSignDocumentStatusId) FROM DocuSignDocumentStatusTxn WITH(NOLOCK) WHERE DocuSignDocumentStatusId NOT IN (2,3) AND EnvelopeId = DSCT.EnvelopeId) = 0 AND (SELECT DocuSignEnvelopeStatusId FROM DocuSignEnvelopeStatusTxn WITH (NOLOCK) WHERE DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId)) NOT IN (1) THEN 100 
             --WHEN (SELECT COUNT(DocuSignDocumentStatusId) FROM DocuSignDocumentStatusTxn WITH(NOLOCK) WHERE DocuSignDocumentStatusId IN (1) AND EnvelopeId = DSCT.EnvelopeId) > 0 AND (SELECT DocuSignEnvelopeStatusId FROM DocuSignEnvelopeStatusTxn WITH (NOLOCK) WHERE DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId)) NOT IN (1)
             --THEN 100 - (100 * ((SELECT COUNT(1) FROM DocuSignDocumentStatusTxn WITH(NOLOCK) WHERE DocuSignDocumentStatusId IN (1) AND DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId))) / (SELECT COUNT(1) FROM DocuSignDocumentStatusTxn WITH(NOLOCK) WHERE DocuSignId = (SELECT DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId)))
             --ELSE 0 END AS 'percentage',
             --   (SELECT TOP 1 LOWER(DSEM.StatusText) FROM DocuSignEnvelopeStatusTxn DSEST WITH (NOLOCK) JOIN DocuSignEnvelopeStatusMaster DSEM WITH (NOLOCK) ON DSEST.DocuSignEnvelopeStatusId = DSEM.DocuSignEnvelopeStatusId AND DocuSignId = (SELECT DISTINCT TOP 1 DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnevelopId) ORDER BY 1 DESC) AS envelopeStatus
             --   ,ISNULL(DSCT.EnvelopeSubject,'Please DocuSign : ' + DSCT.Name) As envelopeSubject			    
             --   ,DSCT.RequirementID
             --   ,DDST.LastpUdatedDate AS envelopeTime
             --         FROM DocuSignDocumentTxn DDT WITH (NOLOCK)
             --              JOIN DocuSignDocumentStatusTxn DDST WITH (NOLOCK) ON DDT.DocuSignDocumentTxnId = DDST.DocuSignDocumentTxnId
             --              JOIN DocuSignClientTxn DSCT WITH (NOLOCK) ON DSCT.DocuSignId = DDT.DocuSignId
             --              JOIN DocuSignDocumentStatusMaster DDSM WITH (NOLOCK) ON DDSM.DocuSignDocumentStatusId = DDST.DocuSignDocumentStatusId
             --         WHERE DSCT.EnvelopeId = @EnevelopId
             --         GROUP BY documentId,
             --                  DocumentName,
             --                  StatusText,
             --                  EnvelopeId,
             --                  DDST.DocuSignDocumentStatusId,DSCT.RequirementID,EnvelopeSubject,DSCT.Name,DDST.LastpUdatedDate;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO


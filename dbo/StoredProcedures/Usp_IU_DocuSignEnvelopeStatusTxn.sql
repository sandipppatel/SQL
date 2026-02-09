CREATE PROCEDURE [Usp_IU_DocuSignEnvelopeStatusTxn]   
-- =================================================   
-- Author:    Vaibhavi Raval   
-- Create date: 12th Sept 2019  
-- Description:  To save envelope status / document status and documents - docusign   
-- EXEC Usp_IU_DocuSignEnvelopeStatusTxn 'b5c6c938-98c2-4626-b118-ca082381bf58', 512, "2", "2019 PAYROLL SCHEDULE.pdf", "Pending", 2  
-- =================================================  
-- Add the parameters for the stored procedure here   
@EnvelopeId     VARCHAR(155)  = NULL,  
@DocuSignId     INT           = 0,  
@DocumentId     VARCHAR(50)   = NULL,  
@DocumentName   VARCHAR(1000) = NULL,  
@DocumentStatus VARCHAR(100)  = NULL,  
@EnvelopeStatus INT  = 1  
AS  
     BEGIN   
         -- SET NOCOUNT ON added to prevent extra result sets from   
         -- interfering with SELECT statements.   
         SET NOCOUNT ON;  
         BEGIN TRY   
             -- Insert statements for procedure here   
             DECLARE @DSId INT= 0;  
     IF @DocuSignId = 0  
     BEGIN  
    SET @DocuSignId = (SELECT DISTINCT TOP 1 DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnvelopeId)  
     END  
             SET @DSId = @DocuSignId;  
               
             IF(@EnvelopeId <> ''  
                OR @EnvelopeId IS NOT NULL)  
               AND @DSId <> 0  
                 BEGIN  
       --BEGIN TRANSACTION;  
                     IF NOT EXISTS  
                     (  
                         SELECT 1  
                         FROM DocuSignEnvelopeStatusTxn WITH (NOLOCK)  
                         WHERE DocuSignId = @DSId  
                     )  
                         BEGIN                             
                             INSERT INTO DocuSignEnvelopeStatusTxn  
                             (DocuSignId,  
                              DocuSignEnvelopeStatusId,  
                              LastUpdatedDate,  
								FromPortal  
                             )  
                             VALUES  
                             (@DSId,  
                              @EnvelopeStatus,  
                              GETDATE(),  
      2  
                             );  
                         END;  
     ELSE  
     BEGIN  
        UPDATE DocuSignEnvelopeStatusTxn SET DocuSignEnvelopeStatusId = @EnvelopeStatus, FromPortal = 2  
        WHERE DocuSignId = @DSId  
     END  
                     IF NOT EXISTS  
                     (  
                         SELECT 1  
                         FROM DocuSignDocumentTxn WITH (NOLOCK)  
                         WHERE DocumentName = @DocumentName and DocumentId = @DocumentId AND DocuSignId = @DSId  
                     )  
                         BEGIN  
                             INSERT INTO DocuSignDocumentTxn(DocuSignId,DocumentId,DocumentName)  
                             VALUES  
                             (@DSId,  
                              @DocumentId,  
                              @DocumentName  
                             );                                        
         INSERT INTO DocuSignDocumentStatusTxn  
         (  
        DocuSignId,  
        DocuSignDocumentStatusId,  
        LastpUdatedDate,  
        DocuSignDocumentTxnId  
         )  
                             VALUES  
                             (@DSId,  
                             (  
                                 SELECT DocuSignDocumentStatusId  
                                 FROM DocuSignDocumentStatusMaster WITH (NOLOCK)  
                                 WHERE StatusText = @DocumentStatus  
                             ),  
                              GETDATE(),  
      (SELECT MAX(DocuSignDocumentTxnId) FROM DocuSignDocumentTxn WITH (NOLOCK) WHERE DocumentName = @DocumentName and DocumentId = @DocumentId AND DocuSignId = @DSId));  
                         END;  
     ELSE   
     BEGIN  
        UPDATE DocuSignDocumentStatusTxn SET  
        DocuSignDocumentStatusId = ( SELECT DocuSignDocumentStatusId  
                                 FROM DocuSignDocumentStatusMaster WITH (NOLOCK)  
                                 WHERE StatusText = @DocumentStatus),   
         LastpUdatedDate = GETDATE()   
         WHERE DocuSignDocumentTxnId = (SELECT DocuSignDocumentTxnId FROM DocuSignDocumentTxn WITH (NOLOCK) WHERE DocumentName = @DocumentName and DocumentId = @DocumentId AND DocuSignId = @DSId)  
     END                     
       --COMMIT TRANSACTION;  
                 END;         
         END TRY  
         BEGIN CATCH  
             --IF @@TRANCOUNT > 0  
             --    BEGIN  
             --        ROLLBACK TRANSACTION;  
             --    END;  
             EXEC Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT ON;  
     END;

GO


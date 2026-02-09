CREATE PROCEDURE [Usp_App_IU_DocuSignEnvelopeStatusTxn]   
-- =================================================   
-- Author:    Sandip Patel  
-- Create date: 19th Sept 2019  
-- Description:  To save envelope status / document status and documents - docusign   
-- EXEC Usp_App_IU_DocuSignEnvelopeStatusTxn '51586415-80cb-4556-9cd9-fccecd65165d', 0, "2", "2019 PAYROLL SCHEDULE.pdf", "Completed", 2  
-- Remarks : Document Updated from Portal.  -> 1 = From App and 2 = From Career Portal    
-- =================================================  
-- Add the parameters for the stored procedure here   
--DECLARE  
@EnvelopeId     VARCHAR(155)  = NULL,    
@DocumentId     VARCHAR(1000)   = NULL,    
@DocumentName   VARCHAR(max) = NULL,   
@DocumentStatus VARCHAR(500)  = NULL,   
@EnvelopeStatus INT  = 1     
AS  
     BEGIN   
         -- SET NOCOUNT ON added to prevent extra result sets from   
         -- interfering with SELECT statements.   
         SET NOCOUNT ON;  
         BEGIN TRY   
             -- Insert statements for procedure here   
             DECLARE @DocuSignId INT = 0,@DSId INT= 0;  
     IF @DocuSignId = 0  
     BEGIN  
    SET @DocuSignId = (SELECT DISTINCT TOP 1 DocuSignId FROM DocuSignClientTxn WITH (NOLOCK) WHERE EnvelopeId = @EnvelopeId)  
     END  
             SET @DSId =  
             (  
                 SELECT DISTINCT TOP 1 DocuSignId  
                 FROM DocuSignClientTxn WITH (NOLOCK)  
                 WHERE DocuSignId = @DocuSignId  
             );  
  
     IF Object_id('tempdb.dbo.#DocumentIdS') IS NOT NULL  
    BEGIN  
    DROP TABLE #DocumentIdS  
    END  
     
    SELECT * INTO #DocumentIdS FROM DBO.Split(@DocumentId,',')  
  
     IF Object_id('tempdb.dbo.#DocumentStatusS') IS NOT NULL  
    BEGIN  
    DROP TABLE #DocumentStatusS  
    END  
  
    SELECT * INTO #DocumentStatusS FROM DBO.Split(@DocumentStatus,',')  
  
     IF Object_id('tempdb.dbo.#DocumentNameS') IS NOT NULL  
    BEGIN  
    DROP TABLE #DocumentNameS  
    END  
  
    SELECT * INTO #DocumentNameS FROM DBO.Split(@DocumentName,',')  
  
  
             IF(@EnvelopeId <> ''  
                OR @EnvelopeId IS NOT NULL)  
               AND @DSId <> 0  
                 BEGIN  
       BEGIN TRANSACTION;  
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
      1  
                             );  
                         END;  
     ELSE  
     BEGIN  
        UPDATE DocuSignEnvelopeStatusTxn SET DocuSignEnvelopeStatusId = @EnvelopeStatus, FromPortal = 1  
        WHERE DocuSignId = @DSId  
     END  
  
    DECLARE @min int  = 1  
    WHILE  @min <= (Select Max(Id) from #DocumentIdS WITH(NOLOCK))  
    BEGIN  
    DECLARE @DID VARCHAR(100) = '', @DNm VARCHAR(150) = '', @StatusText varchar(50) = ''  
    Select @DID = DATA FROM #DocumentIdS Where ID  = @min  
    Select @DNm = DATA FROM #DocumentNameS Where ID  = @min  
    Select @StatusText = DATA FROM #DocumentStatusS Where ID  = @min  
  
    ----Select @DID, @DNm, @StatusText, @min  
      
                     IF NOT EXISTS  
                     (  
                         SELECT 1  
                         FROM DocuSignDocumentTxn WITH (NOLOCK)  
                         WHERE DocumentName = @DNm and DocumentId = @DID AND DocuSignId = @DSId  
                     )  
                         BEGIN  
                             INSERT INTO DocuSignDocumentTxn(DocuSignId,DocumentId,DocumentName)  
                             VALUES  
                             (@DSId,  
                              @DID,  
                              @DNm  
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
                                 WHERE StatusText = @StatusText  
                             ),  
                              GETDATE(),  
      (SELECT MAX(DocuSignDocumentTxnId) FROM DocuSignDocumentTxn WITH (NOLOCK) WHERE DocumentName = @DNm and DocumentId = @DID AND DocuSignId = @DSId));  
                         END;  
     ELSE   
     BEGIN  
     --Select 'Update', @min  
        UPDATE DocuSignDocumentStatusTxn SET  
        DocuSignDocumentStatusId = ( SELECT DocuSignDocumentStatusId  
                                 FROM DocuSignDocumentStatusMaster WITH (NOLOCK)  
                                WHERE StatusText = @StatusText),   
         LastpUdatedDate = GETDATE()   
         WHERE DocuSignDocumentTxnId = (SELECT DocuSignDocumentTxnId FROM DocuSignDocumentTxn WITH (NOLOCK) WHERE DocumentName = @DNm and DocumentId = @DID AND DocuSignId = @DSId)  
     END        
  
     SET @min = @min + 1  
    END   
  
       COMMIT TRANSACTION;  
                 END;  
    --Select @@TRANCOUNT  
       IF @@TRANCOUNT = 0  
    BEGIN  
        SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1,228);  
    END  
             
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 BEGIN  
                     ROLLBACK TRANSACTION;  
     SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0, 215);  
                 END;  
             EXEC Usperrorhandling;  
         END CATCH;  
         SET NOCOUNT ON;  
     END;

GO


CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_GetEmailToCandidate]  
-- =============================================  
-- Author       : Sandip Patel
-- Create date  : 09-Jan-2026
-- Description  : Sent email Fetched
-- Parameters   : Exec [USP_SC_LinkedServer_GetEmailToCandidate] 6741309
-- =============================================  --Change history   
--sr no     Name                DAte                     Change   
--1    
-- =============================================  
--DECLARE  

  @EmailToCandidateID INT= 0  
      
AS  
BEGIN  
  
 BEGIN TRY  
 -- SET NOCOUNT ON added to prevent extra result sets from  
   
 SET NOCOUNT ON;  
  
  
  SELECT erm.EmailToCandidateID  
   ,erm.FromEmailID  
   ,FromEmail=fm.Email  
   ,erm.EmailTo     
   ,erm.EmailSubject  
   ,erm.EmailBody  
   ,erm.EmailSentDate  
   ,erm.EmailSentTypeID    
   ,erm.RequirementID  
   ,isnull(cc.CCTo,'' ) as CCTo  
   ,isnull(bcc.BCCTo,'') as BCCTo  
   ,EmailForward= CAST('<b>To:</b>' as varchar)+ CAST(ISNULL(erm.EmailTo,'') as varchar(max))+ CAST('<br/><b>From:</b>' as varchar)+ CAST(ISNULL(fm.Email,'') as varchar)+ CAST('<br/><b>Sent:</b>' as varchar)+ CAST(ISNULL(erm.EmailSentDate,'') as varchar)+
 CAST('<br/>' as varchar)     
 from EmailToCandidate erm WITH (NOLOCK)  
 left join EmailToCandidateBCC bcc WITH (NOLOCK) on bcc.EmailToCandidateID = erm.EmailToCandidateID  
 left join EmailToCandidateCC cc WITH (NOLOCK) on cc.EmailToCandidateID = erm.EmailToCandidateID  
 left join FromEmailMaster fm WITH (NOLOCK) on erm.FromEmailID=fm.FromEmailID  
 where erm.EmailToCandidateID=@EmailToCandidateID  
     
  
   
 SELECT TOP 1 c.EmailReceiveFromSvcID        
    from EmailSendReceiveTxn c WITH (NOLOCK)  
    INNER JOIN EmailToCandidateTxn ETCT WITH(NOLOCK) ON ETCT.EmailToCandidateTxnID = C.EmailToCandidateTxnID   
     where ETCT.EmailToCandidateID = @EmailToCandidateID   
    
  
   
  
    SELECT c.EmailToCandidateAttachmentID  
     ,c.EmailToCandidateID  
     ,c.AttachmentName  
     ,c.DocumentExtension  
     ,c.DocumentType  
     ,c.CreatedModifiedDate   
    from EmailToCandidateAttachment c WITH (NOLOCK)  
     where c.EmailToCandidateID = @EmailToCandidateID  
    
  
   
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO


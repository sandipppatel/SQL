CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_GetEmailReceiveFromSvcMaster]  
-- =============================================  
-- Author       :  Sandip Patel
-- Create date  : 09-Jan-2026
-- Description  : get EmailReceiveFromSvcMaster by Id to genrate emailsend template  
-- Parameters   : Exec [USP_SC_LinkedServer_GetEmailReceiveFromSvcMaster] 6741309
-- =============================================  
 -- Add the parameters for the stored procedure here   
 @ReceiveFromID INT=0   
AS  
BEGIN  
 BEGIN TRY  
   
 SET NOCOUNT ON;  
     
  
        
       SELECT top 10 erm.EmailReceiveFromSvcID  
         ,erm.EmailTo  
         ,erm.EmailFrom as FromEmail  
         ,erm.EmailSubject  
         ,erm.EmailBody  
         ,erm.BodyType  
         ,erm.EmailFolderID     
         ,erm.CompanyID  
         ,erm.EmailActualDate  
         ,EmailReceiveDate=erm.EmailActualDate  
         ,erm.FromEmailID  
         ,isnull(cc.CCTo,'' ) as CCTo  
         ,isnull(bcc.BCCTo,'') as BCCTo  
         ,EmailForward= CAST('<b>To:</b>' as varchar)+CAST(ISNULL(erm.EmailTo,'') as varchar(max))+CAST('<br/><b>From:</b>' as varchar)+CAST(ISNULL(erm.EmailFrom,'') as varchar)+CAST('<br/><b>Sent:</b>' as varchar)+CAST(ISNULL(erm.EmailReceiveDate,'') as 
varchar)  
         from EmailReceiveFromSvcMaster erm with (NOLOCK)  
           left join EmailReceiveFromSvcCC cc WITH (NOLOCK) on cc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID   
           left join EmailReceiveFromSvcBCC bcc WITH (NOLOCK) on bcc.EmailReceiveFromSvcID = erm.EmailReceiveFromSvcID   
           WHERE erm.EmailReceiveFromSvcID=@ReceiveFromID  
   
       select c.EmailReceiveFromSvcAttachmentID  
           ,c.EmailReceiveFromSvcID  
           ,c.AttachmentName  
           ,c.DocumentExtension  
           ,c.DocumentType  
           ,c.CreatedModifiedDate   
           ,EmailToCandidateAttachmentID=c.EmailReceiveFromSvcAttachmentID  
          FROM EmailReceiveFromSvcAttachment c WITH (NOLOCK)  
           WHERE c.EmailReceiveFromSvcID =@ReceiveFromID  

  
  
      
 END TRY         
    BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO


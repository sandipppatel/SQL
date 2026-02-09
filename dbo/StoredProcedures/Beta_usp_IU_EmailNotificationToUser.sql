
CREATE PROCEDURE [dbo].[Beta_usp_IU_EmailNotificationToUser]      
-- =============================================      
-- Author  : HARESH KYADA      
-- Create date : 09/13/2017      
-- Description : Insert EmailNotificationToUser generate INTERNAL NOTIFICATION EMAIL      
--  Parameters : Exec [usp_IU_EmailNotificationToUser]       
-- =============================================      
--Update History :-              
------------------------------------------------------------------------------------------------------              
--SrNo.     UpdatedDate        UpdatedBy                     Description              
--1         05-Mar-2025        Srishti Gaur        EmailBody types changed to nvarchar - to store inr symbol    
    
-- Add the parameters for the stored procedure here      
      
@EmailTo VARCHAR(1000)=NULL,      
@EmailBCC VARCHAR(1000)=NULL,      
@EmailCC VARCHAR(1000)=NULL,      
@EmailSubject VARCHAR(1000)=NULL,      
@EmailBody NVARCHAR(MAX)=NULL,      
@FromEmailID INT=NULL,      
@SenderUserID INT=NULL,      
@CompanyID TINYINT=NULL,      
@ID INT OUTPUT      
,@RequirementID INT=NULL      
,@CandidateID INT=NULL      
,@ResumeID INT=NULL      
AS      
BEGIN      
 BEGIN TRY      
 -- SET NOCOUNT ON added to prevent extra result sets from      
       
  SET NOCOUNT ON;      
 --DECLARE @ID INT=0      
  --IF @FromEmailID IS NULL OR @FromEmailID=0      
  -- BEGIN      
  --  SET @FromEmailID=1      
  -- END      
  INSERT INTO [dbo].[EmailNotificationToUser]      
   (EmailTo,      
   EmailBCC,      
   EmailCC,      
   EmailSubject,      
   EmailBody,      
   SentDate,      
   FromEmailID,      
   SenderUserID,      
   IsMailSent      
   ,CompanyID      
   ,RequirementID       
   ,CandidateID      
   )        
   VALUES       
   (                  
   @EmailTo,        
   @EmailBCC,      
   @EmailCC,      
   @EmailSubject,      
   @EmailBody,      
   GETDATE(),      
   @FromEmailID,      
   @SenderUserID,      
   0,      
   @CompanyID      
   ,@RequirementID      
   ,@CandidateID      
   )       
  SET  @ID =  IDENT_CURRENT('EmailNotificationToUser')       
      
  --if resumeID param value exist than attach this resume into submission followup email notifcation       
  IF(@ResumeID>0 AND @ResumeID IS NOT NULL) AND (@ID>0)      
   BEGIN      
    INSERT INTO EmailToNotificationAttachment(      
     EmailNotificationToUserID      
     ,AttachmentName      
     ,AttachedDocument      
     ,DocumentExtension      
     ,DocumentType      
     ,CreatedModifiedDate      
     ,CompanyID      
    )      
    SELECT @ID,FileName as AttachmentName,FileContent as AttachedDocument      
     ,FileExtension as DocumentExtension      
     ,FileType as DocumentType      
     ,GETDATE() as CreatedModifiedDate      
     ,CompanyID      
     FROM SubmissionResume SR WITH(NOLOCK)      
     INNER JOIN SubmissionResumeTxn SRT WITH(NOLOCK)      
      ON SRT.ResumeID=SR.ResumeID      
     WHERE SR.ResumeID=@ResumeID      
   END      
 END TRY             
  BEGIN CATCH      
   EXEC dbo.uspErrorHandling       
  END CATCH;      
END

GO


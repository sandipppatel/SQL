CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_CandidateEmailInbox_Communication]    
/*    
Author  : Sandip Patel 
Created date: 06-Jan-2026
Description : Candidate  Email Inbox   

Parameters : 
    
EXEC  [dbo].[USP_SC_LinkedServer_CandidateEmailInbox_Communication]           
     @LinkID = 'CBB79957-248E-4C58-80C3-D9D3E3C67685'

--==============================================   
-- Changes History  
-- SrNo  Date  Updated by     Desc  


*/    
 @LinkID uniqueidentifier = NULL   
 AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
   
   SELECT DISTINCT rvc.EmailReceiveFromSvcID    
        ,rvc.EmailFrom    
        ,rvc.EmailBody    
        ,FORMAT(rvc.EmailActualDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReceiveDate    
        ,rvc.EmailSubject    
        ,RM.RequirementID    
        ,RM.RequirementCode    
        ,IsReply = CASE     
         WHEN (select count(0) from EmailSendReceiveTxn EST WITH (NOLOCK) where     
           EST.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
         and  EST.EmailStatusID = 1 )>0    
          THEN 1    
         ELSE 0    
         END    
        ,IsAttachementExist =  CASE WHEN (SELECT    
        Count(1) FROM EmailReceiveFromSvcAttachment ESAT WITH (NOLOCK)    
       WHERE ESAT.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID) > 0 THEN 1 ELSE 0 END    
       ,ISNULL(EackF.AcknowledgeFlag, 0) AS AcknowledgeFlag    
       ,rvcCan.CandidateID 
       ,0 AS IsRangamWorks
       ,JobTitleText as JobTitle
       FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)    
       INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
       LEFT OUTER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
       LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = rvcRe.RequirementID    
       left outer join JobTitleMaster JTM with(nolock) on rm.JobtitleID= JTM.JobTitleID
       LEFT OUTER JOIN EmailReceiveFromSvcACKFlag EackF WITH (NOLOCK) ON EackF.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID    
       WHERE EXISTS(Select 1 from CandidateMaster cm with(nolock) WHERE  cm.CandidateID = rvcCan.CandidateID
                    AND CM.LinkID = @LinkID)

        
 
 END TRY    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO


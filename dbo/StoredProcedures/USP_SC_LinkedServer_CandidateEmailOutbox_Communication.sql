CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_CandidateEmailOutbox_Communication]     
/*    
 Author  : Sandip Patel   
 Created date: 07-Jan-2026
 Description : Candidate Email Outbox communication     
         
  Parameters : 
  EXEC [dbo].[USP_SC_LinkedServer_CandidateEmailOutbox_Communication]     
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
    
    select etc.EmailToCandidateID    
        ,EmailTo = isnull( (Select Top 1 CM1.Email FROM CandidateMaster cm1 with(nolock) WHERE  cm1.CandidateID = ETXN.CandidateID ) ,etc.EmailTo)    
        ,etc.EmailSubject    
        ,etc.EmailBody    
        ,FORMAT(ERF.EmailReadDate, 'MM/dd/yyyy HH:mm:ss') AS EmailReadDate    
        ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate    
        ,RM.RequirementID    
        ,rm.RequirementCode    
        ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy    
        ,ETXN.CandidateID     
        ,IsAttachementExist =  CASE WHEN (SELECT    
         Count(1) FROM EmailToCandidateAttachment ESAT WITH (NOLOCK)    
         WHERE ESAT.EmailToCandidateID = etc.EmailToCandidateID) > 0 THEN 1 ELSE 0 END
        ,0 AS IsRangamWorks
        ,JobTitleText as JobTitle
       from EmailToCandidate etc with(nolock)    
       INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID    
       left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID    
       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID    
       left outer join JobTitleMaster JTM with(nolock) on rm.JobtitleID= JTM.JobTitleID
       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID    
       WHERE EXISTS(Select 1 from CandidateMaster cm with(nolock) WHERE  cm.CandidateID=ETXN.CandidateID
                    AND CM.LinkID = @LinkID)

END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO


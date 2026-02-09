CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_CandidateSMS_Communication]     
/*    
 Author  : Sandip Patel   
 Created date: 06-Jan-2026  
 Description : Candidate SMS         
  Parameters : EXEC  [dbo].[USP_SC_LinkedServer_CandidateSMS_Communication]   
                @LinkID = 'CBB79957-248E-4C58-80C3-D9D3E3C67685'  
  
  
--==============================================     
--Changes History    
--SrNo  Date        Updated by        Desc    
  1     1/19/2026   Vishakha Thorave   changes the SMS status from "Send" to "sent" 
*/    
--DECLARE    
 @LinkID uniqueidentifier = NULL     
AS    
BEGIN    
  BEGIN TRY    
    SET NOCOUNT ON  
  
   SELECT SMS.SMSID    
    ,sms.SMSBody    
    ,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate    
    ,rm.RequirementID    
    ,ISNULL(rm.RequirementCode,'--') AS RequirementCode    
    ,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Sent' ELSE  'Receive' END    
    ,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END    
    , null SMSLogby    
    , null SMSLogByID    
    ,0 AS IsRangamWorks  
    ,JobTitleText as JobTitle  
   FROM SMSMaster SMS WITH(NOLOCK)    
    LEFT JOIN RequirementMaster rm WITH(NOLOCK) ON rm.RequirementID=SMS.RequirementID    
    LEFT JOIN JobTitleMaster JTM with(nolock) on rm.JobtitleID= JTM.JobTitleID  
   WHERE EXISTS(Select 1 from CandidateMaster cm with(nolock) WHERE  cm.CandidateID = SMS.CandidateID  
                    AND CM.LinkID = @LinkID)  
  
                       
  END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO


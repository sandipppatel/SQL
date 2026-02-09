CREATE    PROCEDURE [Beta_Usp_GetAll_CandidateWiseSMSDetails]  
/*-----------------------------------------------------------  
Author  : Sweta Rana  
Created On : 1-3-2019  
Description : Get All SMS CandidateWise  
Parameters : EXEC  [dbo].[Beta_Usp_GetAll_CandidateWiseSMSDetails]  
    @CandidateID=937767  
    ,@RequirementID INT = 33481  
      
*/--------------------------------------------------------------------  
  @CandidateID INT = 0
  ,@RequirementID INT = 0  
  ,@CompanyID tinyint = 0  
   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
      
  
  SELECT SMS.SMSID     
   ,sms.SMSBody  
   ,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate  
   ,sms.CandidateID  
   ,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName  
   ,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END  
   ,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END  
   ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby  
   ,um.UserID as SMSLogByID  
   ,rm.RequirementID  
   ,rm.RequirementCode  
    ,COUNT(1) over() as TotalCount     
  FROM SMSMaster SMS WITH(NOLOCK)      
   INNER JOIN CandidateMaster cm WITH(NOLOCK)      
    ON cm.CandidateID=SMS.CandidateID     
   LEFT JOIN UserMaster um WITH(NOLOCK)  
    ON um.UserID=SMS.UserID  
   LEFT JOIN RequirementMaster rm with(nolock)  
    on rm.RequirementID=SMS.RequirementID  
  
  WHERE SMS.CandidateID = @CandidateID  
   AND SMS.RequirementID = @RequirementID  
   AND SMS.CompanyID=@CompanyID  
    
  ORDER BY SMSID Desc  
    
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO


  
CREATE PROCEDURE [Usp_SC_Get_SMSCompose_Resend]      
-- =============================================      
-- Author  : Vishakha Thorave     
-- Create date : 08-11-2025     
-- Description : Get SMS Text Actionwise.      
-- Parameters : Exec [Usp_SC_Get_SMSCompose_Resend] 136097,1513717,1    
-- =============================================      
@SmsID int = 0,      
@CandidateID INT = 0,    
@CompanyID INT = 0    
    
AS      
BEGIN      
 BEGIN TRY      
 SET NOCOUNT ON;      
      
 SELECT     
  cm.CandidateID,    
  SMSBody = S.SMSBody,    
  cm.Home,    
  cm.Work,    
  cm.Mobile,    
  -- UserID = @UserID,      
  --CompanyID = @CompanyID,    
  S.RequirementID,    
  S.ActionID,   
  s.IsSMSReceiveOrSend,  
  R.RequirementCode    
 FROM SMSMaster S    
 INNER JOIN Beta_vw_Candidate_All_Detail CM WITH (NOLOCK)    
  ON S.CandidateID = CM.CandidateID    
 INNER JOIN RequirementMaster R WITH (NOLOCK)    
  ON R.RequirementID = S.RequirementID    
 WHERE CM.CompanyID = @CompanyID    
   AND S.SMSID = @SmsID    
   AND CM.CandidateID = @CandidateID;    
          
  SET NOCOUNT OFF;      
 END TRY             
    BEGIN CATCH      
    EXEC dbo.uspErrorHandling       
  END CATCH;      
END

GO


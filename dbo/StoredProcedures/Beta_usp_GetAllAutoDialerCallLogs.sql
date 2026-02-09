    
-- =============================================    
-- Author        : Final Patel    
-- Create date   : 2025-04-09    
-- Description   : Retrieve all AutoDialer Call Logs with associated Call Status Text    
-- Parameters    : EXEC [dbo].[Beta_usp_GetAllAutoDialerCallLogs]    
-- =============================================    
    
CREATE PROCEDURE [dbo].[Beta_usp_GetAllAutoDialerCallLogs]    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT     
        ADCL.AutoDialerCallLogID,  
   ADCL.MultipleSelectionID  
, ADCL.CallStatusID  
, ADCL.CallStartTime  
, ADCL.CallEndTime  
, ADCL.UserID  
, ADCL.UserPhoneNumber  
, ADCL.CandidatePhoneNumber  
, ADCL.IsAnsweredByHuman  
, ADCL.RequirementCallingScriptTxnID  
, ADCL.RequirementVoiceNoteTxnID  
, ADCL.TwilioCallSID  
, ADCL.IsActive  
, ADCL.CreatedDate  
, ADCL.CreatedBy  
, ADCL.ModifiedDate  
, ADCL.ModifiedBy,    
        CSM.CallStatusText    
    FROM AutoDialerCallLogs ADCL WITH (NOLOCK)    
    LEFT JOIN CallStatusMaster CSM WITH (NOLOCK) ON ADCL.CallStatusID = CSM.CallStatusID;    
END;

GO


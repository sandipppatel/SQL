

CREATE PROCEDURE [Beta_usp_Get_CandidateCallConversationTxn] 
/*
Author		:	Sweta Rana
Created ON.	:	15/11/2018	
Description :	Flag for individual candidate


   exec [Beta_usp_Get_CandidateCallConversationTxn] @CandidateID=210473,@RequirementID=5618,@TemplateID=18
   exec [Beta_usp_Get_CandidateCallConversationTxn] @CandidateCallConversationTxnID=41

*/
  
	@CandidateCallConversationTxnID int=0
 ,@CompanyID tinyint=1
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateCallConversationTxnID<>0)
		BEGIN
		 SELECT  cctxn.CandidateCallConversationTxnID as CallScreenScriptModelID
				,CONVERT(varchar,NULLIF(cctxn.CandidateCallConversationDate,'') ,101)  as CallDate					   
				,cctxn.ContactNumber as PhoneNumber				
				,cctxn.UserID
				,cm.CandidateID
				,cm.Work
				,cm.Mobile
				,cm.OtherPhoneNumber
				,cm.Home
				,CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' '))AS CandidateName
				,cm.Email as CandidateEmail
				,rm.RequirementID	
				,rm.RequirementCode	
				,clm.ClientName	
				,jtm.JobTitleText as JobTitle
				,clm.IsSubmissionConfirmationRequired
				,cc.CallConversationID
				,cc.TemplateID
				,cc.CallConversationText as Script
				,cc.CallSummary as Summary
				,s.SelectionID
				,scd.SubmissionConfirmedDetailID
				,PortalNameID=(SELECT TOP 1 PortalNameID From CandidatePortal CP with(NOLOCK) where cp.CandidateID=S.CandidateID and CP.PortalNameID=18)
				
						
			from CandidateCallConversationTxn cctxn with (NOLOCK)
			left join CallConversation cc with (NOLOCK) on cc.CallConversationID=cctxn.CallConversationID
			left join RequirementMaster rm with (NOLOCK) on rm.RequirementID=cctxn.RequirementID
			left join JobTitleMaster jtm with (NOLOCK) on rm.JobTitleID=jtm.JobTitleID
			left join ClientMaster clm with (NOLOCK) on clm.ClientID=rm.ClientID
			
			left join CandidateMaster cm with (NOLOCK) on cm.CandidateID=cctxn.CandidateID
			left join Selection s with (NOLOCK) on s.CandidateID=cctxn.CandidateID and s.RequirementID=cctxn.RequirementID
			left join SubmissionConfirmedDetail scd with (NOLOCK) on s.SelectionID=scd.SelectionID
			
			where cctxn.CandidateCallConversationTxnID=@CandidateCallConversationTxnID	
			and cctxn.CompanyID=@CompanyID
		END						
	

		
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


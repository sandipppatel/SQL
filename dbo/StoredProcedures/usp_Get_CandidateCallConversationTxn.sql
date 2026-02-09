

CREATE PROCEDURE [usp_Get_CandidateCallConversationTxn] 
/*
Author		:	Nikita
Created ON.	:	11/01/2016	
Description :	Flag for individual candidate
Parameter	:	
	update By: Haresh Kyada
		Date : 07/06/2017
		Desc : Candidate portal check for call log

   exec [usp_Get_CandidateCallConversationTxn] @CandidateID=210473,@RequirementID=5618,@TemplateID=18
   exec [usp_Get_CandidateCallConversationTxn] @CandidateCallConversationTxnID=41

*/
  @CandidateID INT = 0
 ,@RequirementID int=0
 ,@TemplateID int=0
 ,@CandidateCallConversationTxnID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateCallConversationTxnID<>0)
		BEGIN
		 select  cctxn.CandidateCallConversationTxnID as CallScreenScriptModelID
				,CONVERT(varchar,NULLIF(cctxn.CandidateCallConversationDate,'') ,101)  as CallDate					   
				,cctxn.ContactNumber as PhoneNumber
				,cctxn.UserID
				,cm.CandidateID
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
				,PortalNameID=(select PortalNameID From CandidatePortal CP with(Nolock) where cp.CandidateID=S.CandidateID and CP.PortalNameID=18)
						
			from CandidateCallConversationTxn cctxn with (nolock)
			left join CallConversation cc with (nolock) on cc.CallConversationID=cctxn.CallConversationID
			left join RequirementMaster rm with (nolock) on rm.RequirementID=cctxn.RequirementID
			left join JobTitleMaster jtm with (nolock) on rm.JobTitleID=jtm.JobTitleID
			left join ClientMaster clm with (nolock) on clm.ClientID=rm.ClientID
			
			left join CandidateMaster cm with (nolock) on cm.CandidateID=cctxn.CandidateID
			left join Selection s with (nolock) on s.CandidateID=cctxn.CandidateID and s.RequirementID=cctxn.RequirementID
			left join SubmissionConfirmedDetail scd with (nolock) on s.SelectionID=scd.SelectionID
			
			
			where cctxn.CandidateCallConversationTxnID=@CandidateCallConversationTxnID	
		END						
	IF(@CandidateID<>0 and @RequirementID<>0 and @TemplateID<>0)
		BEGIN
			select  cc.CallConversationID
					,cc.CallConversationText
					,cc.CallSummary
					,cc.TemplateID			
			from CandidateCallConversationTxn cctxn with (nolock)
			left join CallConversation cc with (nolock) on cc.CallConversationID=cctxn.CallConversationID
			where cctxn.CandidateID=@CandidateID 
				and cctxn.RequirementID=@RequirementID
				and cc.TemplateID=@TemplateID	
		END

		
		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


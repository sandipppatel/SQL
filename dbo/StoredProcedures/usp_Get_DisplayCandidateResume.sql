
CREATE PROCEDURE [usp_Get_DisplayCandidateResume] 
/*
Author		:	Nikita
Created ON.	:	08/10/2015
Description :	Display Resume for individual candidate
Parameter	:	exec [usp_Get_DisplayCandidateResume]  97
   
*/
 @CandidateID INT = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	select  dcr.DisplayCandidateResumeID
			,dcr.CandidateID
			,dcr.HTMLResumeContent					
	from DisplayCandidateResume dcr with (nolock)
	where dcr.CandidateID=@CandidateID	
	
 
	 select ccTxn.CandidateCallConversationTxnID
			,tm.TemplateTitle
			,cc.CallSummary
			,FORMAT(ccTxn.CandidateCallConversationDate , 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate
			,rm.RequirementID
			,rm.RequirementCode
			,um.DisplayUserName as CallLogby
			,um.UserID as CallLogByID
		 	,COUNT(1) over() as TotalCount
			 from CallConversation cc with(nolock)
			 left join TemplateMaster tm with(nolock)
				on tm.TemplateID=cc.TemplateID
			inner join CandidateCallConversationTxn ccTxn with(nolock)
				on ccTxn.CallConversationID=cc.CallConversationID
			inner join RequirementMaster rm with(nolock)
				on rm.RequirementID=ccTxn.RequirementID
			inner join UserMaster um with(nolock)
				on um.UserID=ccTxn.UserID
			where ccTxn.CandidateID=@CandidateID
			and  tm.TemplateID not in(12,19)
			and CandidateCallConversationDate>=dateadd(hour,-24,GETDATE())
			Order by ccTxn.CandidateCallConversationDate desc


			select fm.FlagName,cf.Comment from CandidateFlag cf with(nolock)inner join  
			FlagMaster fm with(nolock) on fm.FlagID=cf.FlagID
			where cf.CandidateID=@CandidateID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


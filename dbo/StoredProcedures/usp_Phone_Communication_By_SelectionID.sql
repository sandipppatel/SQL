

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Phone_Communication_By_SelectionID] 
--Author		:	Haresh Kyada
--Created date	:	20-07-2018
--Description	:	Requirement OR Candidate Outbox
--					Change Added etension in sentby -nikita --18/7/2016
(
	@SelectionID int= NULL
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
	select ccTxn.CandidateCallConversationTxnID
			,tm.TemplateTitle
			,cc.CallSummary
			,FORMAT(ccTxn.CandidateCallConversationDate , 'MM/dd/yyyy HH:mm:ss') AS CandidateCallConversationDate
			,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS CallLogby
			from CallConversation cc with(nolock)
			left join TemplateMaster tm with(nolock)
				on tm.TemplateID=cc.TemplateID
			inner join CandidateCallConversationTxn ccTxn with(nolock)
				on ccTxn.CallConversationID=cc.CallConversationID
			inner join UserMaster um with(nolock)
				on um.UserID=ccTxn.UserID
			inner join Selection s with(nolock) on s.CandidateID=ccTxn.CandidateID and s.RequirementID=ccTxn.RequirementID
			where s.SelectionID=@SelectionID
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


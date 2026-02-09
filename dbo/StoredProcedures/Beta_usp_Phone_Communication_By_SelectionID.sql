
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_Phone_Communication_By_SelectionID] 
--Author		:	Haresh Kyada
--Created date	:	11/26/2018
--Description	:	Requirement OR Candidate Outbox
(
@SelectionID INT= NULL
,@CompanyID TINYINT=NULL
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	SELECT ccTxn.CandidateCallConversationTxnID
			,Summary=tm.TemplateTitle
			,CallSummary=cc.CallSummary
			,UserName=Um.DisplayUserName+' X '+isnull(um.Extension,00) 
			,CandidateCallConversationDate=FORMAT(ccTxn.CandidateCallConversationDate , 'MM/dd/yyyy HH:mm:ss')
			
			FROM CallConversation cc WITH(NOLOCK)
			LEFT JOIN TemplateMaster tm WITH(NOLOCK)
				on tm.TemplateID=cc.TemplateID
			INNER JOIN CandidateCallConversationTxn ccTxn WITH(NOLOCK)
				on ccTxn.CallConversationID=cc.CallConversationID
			INNER JOIN UserMaster um WITH(NOLOCK)
				on um.UserID=ccTxn.UserID
			INNER JOIN Selection s WITH(NOLOCK) ON s.CandidateID=ccTxn.CandidateID and s.RequirementID=ccTxn.RequirementID
			where s.SelectionID=@SelectionID
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO


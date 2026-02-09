CREATE PROCEDURE [Beta_usp_CandidateCallPriorityOnRequirement]
/*
Author		: Haresh Kyada
Created On	: 23/03/2020
Description	: Candidate list for call priority of Requirement...............
Parameters	:
			//EXEC  [dbo].[Beta_usp_CandidateCallPriorityOnRequirement] 1,10,376,1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@UserID int = NULL
	,@CompanyID INT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize

	Select 
		RM.RequirementID
		,CM.CandidateID
		,CLM.ClientID
		,CLM.ClientName
		,RM.RequirementCode
		,S.SelectionID
		,SS.ActionID
		,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CM.EMAIL)AS CandidateName
		,CM.EMAIL
		,CM.Mobile
		,ISNULL(PM.PriorityText,'--')as PriorityText
		,PM.PriorityID
		,UM.DisplayUserName AS SubmittedBy
		,AUsr.DisplayUserName AS AssignToUser
		,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID) as DNC
		,Count(1)Over() as TotalCount		
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
		INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
		INNER JOIN UserMaster AUsr WITH(NOLOCK) ON AUsr.UserID = RAT.UserID
		INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
		INNER JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID -- Only open requirement -- Added by Nehal
		LEFT JOIN CandidateCallConversationTxn cct WITH (NOLOCK) ON CCT.RequirementID=s.RequirementID and CCT.CandidateID= S.CandidateID	 
		LEFT JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID	
		WHERE s.CompanyID=@CompanyID
			AND SS.ActionID =1 
			AND MS.ActionTaken=1 
			AND PM.PriorityID = 1
			AND RAT.UserID = @UserID
			AND RST.StatusID = 1 -- Only open requirement -- Added by Nehal
			AND CC.TemplateID is null
				
		ORDER BY CLM.ClientID, RM.RequirementID, MS.ActionTakenDate DESC 
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


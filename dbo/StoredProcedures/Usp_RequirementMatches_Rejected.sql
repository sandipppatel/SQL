


CREATE PROCEDURE [Usp_RequirementMatches_Rejected]
	/*
Author		: Nikita
Created On	: 28/08/2015
Description	: Usp_RequirementMatches_Rejected details...............
Parameters	:
			EXEC  [dbo].[Usp_RequirementMatches_Rejected]
				@PageNo = 1,
				@PageSize = 50,
				@CandidateID=278987,
				@ClientAccountTpyeID =1		
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =9
	,@CandidateID int =null
	,@ClientAccountTpyeID int =1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT RM.RequirementID
			,S.CandidateID
			,S.SelectionID
			,RM.RequirementCode
			,CLM.ClientName
			,isnull(CCT.ClientContactName,'--')as ContactName
			,MS.ActionTakenDate
			,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection	ms  WITH (NOLOCK)
					inner join UserMaster UM  WITH (NOLOCK) on ms.UserID=um.UserID --um.RoleID=8 and 
						where SelectionID= s.SelectionID  and ms.ActionTaken=3)
			,COUNT(S.SelectionID) OVER () TotalCount
			,rTxn.RejectedID
			,rTxn.RejectedComment
			,rtxn.RejectedFromAction	
			,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID) 
			,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							)--Confirmed for this requirement		 
			,CLM.ClientAccountTypeID
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end	
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			INNER JOIN RejectedMaster rTxn WITH (NOLOCK) 
				ON rTxn .MultipleSelectionID= MS.MultipleSelectionID
			LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) 
				ON RVM.RequirementID= RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) 
				ON CCT.ClientContactTxnID= RVM.ClientContactTxnID		
			LEFT JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID= RM.ClientID		
			LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
				ON Hired.CandidateID = s.CandidateID
		WHERE SS.ActionID = @ActionID
			AND MS.ActionTaken=@ActionID
			AND S.CandidateID=@CandidateID				
		ORDER BY S.SelectionID ASC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


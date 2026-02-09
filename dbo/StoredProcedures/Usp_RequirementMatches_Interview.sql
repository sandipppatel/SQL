



CREATE PROCEDURE [Usp_RequirementMatches_Interview]
	/*
Author		: Nikita
Created On	: 28/08/2015
Description	: Usp_RequirementMatches_Interview details...............
Parameters	:
			EXEC  [dbo].[Usp_RequirementMatches_Interview]
				@PageNo = 1,
				@PageSize = 50,
				@CandidateID=452987,
				@ClientAccountTpyeID  =1
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate		
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =5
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
				,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection 	ms WITH (NOLOCK)
						inner join UserMaster UM  WITH (NOLOCK) on  ms.UserID=um.UserID --um.RoleID=8 and
							where SelectionID= s.SelectionID  and ms.ActionTaken=3)
				,COUNT(S.SelectionID) OVER () TotalCount
				,im.InterviewID
				,irm.InterviewResultText
				,irm.InterviewResultID
				,PayRateToCandidate = 
						(SELECT COALESCE(convert(varchar,sm.PayRateToCandidate) + '/','')+ PT.PayRateTypeText as PayRateToCandidate
							FROM SubmissionMaster SM WITH (NOLOCK)  
							INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) 
							ON sTxn.SubmissionID= SM.SubmissionID
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= stxn.MultipleSelectionID
							INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= SM.PayRateTypeID
							where Ms.ActionTaken=3 and MS.SelectionID=S.SelectionID
					     )
				,BillRateFromClient = 
						(SELECT COALESCE(convert(varchar,sm.BillRateFromClient) + '/','')+ PT.PayRateTypeText as PayRateToCandidate
							FROM SubmissionMaster SM WITH (NOLOCK)  
							INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) 
							ON sTxn.SubmissionID= SM.SubmissionID
							INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID= stxn.MultipleSelectionID
							INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= SM.PayRateTypeID
							where Ms.ActionTaken=3 and MS.SelectionID=S.SelectionID
					     )
				,IM.InterviewDateTime
				,IM.InterviewAppeal
				,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID) as DNC
				,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=S.CandidateID) as IsSMS
				,InterviewRefCount = (SELECT COUNT(CF.CandidateID)
									FROM CandidateReference CF WITH (NOLOCK)
									WHERE CF.CandidateID = S.CandidateID)	
				,(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							)--Confirmed for this requirement		 
			as CallConfirmed
			,CLM.ClientAccountTypeID
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end		
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
		INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID		
		INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID= MS.MultipleSelectionID
		INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID= iTxn.InterviewID
		INNER JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID= IM.InterviewResultID
		LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID= RM.RequirementID
		LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID= RVM.ClientContactTxnID		
		LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID= RM.ClientID		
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


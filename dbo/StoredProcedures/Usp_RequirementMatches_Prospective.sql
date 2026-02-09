



CREATE PROCEDURE [Usp_RequirementMatches_Prospective]
	/*
Author		: Nikita
Created On	: 28/08/2015
Description	: Usp_RequirementMatches_Prospective details...............
Parameters	:
			EXEC  [dbo].[Usp_RequirementMatches_Prospective]
				@PageNo = 1,
				@PageSize = 50,
				@CandidateID=634143,
				@ClientAccountTpyeID=1			
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =2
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
			,PRSM.ProspectiveID
			,RM.RequirementCode
			,CLM.ClientName
			,isnull(CCT.ClientContactName,'--')as ContactName
			,MS.ActionTakenDate
			,UM.DisplayUserName AS SubmittedBy	
			,COUNT(S.SelectionID) OVER () TotalCount	
			,PayRateToCandidate = nullif(convert(varchar,PRSM.Amount) + '/'+ PT.PayRateTypeText,'')							
			,BillRateFromClient = 
					(SELECT nullif(convert(varchar,RR.BillRateFromClient) + '/','')+ PT.PayRateTypeText as PayRateToCandidate
						FROM RequirementRate RR WITH (NOLOCK)  
						INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= RR.PayRateTypeID
						where  RR.RequirementID=RM.RequirementID
				     )
			
			,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID)
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=S.CandidateID) as IsSMS 
			,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
							left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
						where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
						)--Confirmed for this requirement		 
			,CLM.ClientAccountTypeID			
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,IsFrontierCRA = case when FCRA.SelectionID is null and rm.ClientID= 29  then 0 else 1 end
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			INNER JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID = Ms.UserID		
			INNER JOIN ProspectiveTXN PTxn WITH (NOLOCK) 
				ON PTxn.MultipleSelectionID= MS.MultipleSelectionID
			INNER JOIN ProspectiveMaster PRSM WITH (NOLOCK) 
				ON PRSM.ProspectiveID= PTxn.ProspectiveID
			INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) 
				ON PT.PayRateTypeID= PRSM.PayRateID
			LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) 
				ON RVM.RequirementID= RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) 
				ON CCT.ClientContactTxnID= RVM.ClientContactTxnID		
			LEFT JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID= RM.ClientID
			LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
				ON Hired.CandidateID = s.CandidateID
			LEFT JOIN CandidateCRA FCRA WITH(NOLOCK) 
				ON FCRA.SelectionID = s.SelectionID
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


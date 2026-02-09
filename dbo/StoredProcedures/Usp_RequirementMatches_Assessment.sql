




CREATE PROCEDURE [Usp_RequirementMatches_Assessment]
	/*
Author		: Nikita
Created On	: 28/08/2015
Description	: RequirementMatches Assessment details...............
Parameters	: exec Usp_RequirementMatches_Assessment
				 @PageNo = 1,
				 @PageSize = 150,
				 @CandidateID=952789,
				 @ActionID  =1,
				 @ClientAccountTpyeID  =1
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate		
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =1
	,@CandidateID int =null
	,@ClientAccountTpyeID int =1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @OLat float
				,@OLong float
		DECLARE @DegToRad float = 57.29577951
		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		Select @OLat=zm.Latitude
				,@OLong=zm.Longitude 
				from CandidateMaster cm
				inner join CandidateContactTxn cct WITH (NOLOCK) ON cm.CandidateID=cct.CandidateID
				inner join AddressMaster am WITH (NOLOCK) ON am.AddressID=cct.AddressID
				inner join ZIPCodeMaster zm WITH (NOLOCK) ON am.ZIPCodeID=zm.ZIPCodeID
				WHERE CM.CandidateID=@CandidateID
		SELECT
			S.SelectionID	
			,S.CandidateID
			,RM.RequirementID
			,RM.RequirementCode
			,ms.ActionTakenDate
			,isnull(CCT.ClientContactName,'--')as ContactName
			,CLM.ClientName
			,UM.DisplayUserName AS SubmittedBy
			,concat( ZM.Latitude, ',',ZM.Longitude) as RequirmentLoc
			,concat( @OLat,',',@OLong ) as CandidateLoc
			,COUNT(S.SelectionID) OVER () TotalCount
			,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=S.CandidateID) 
			--,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=S.CandidateID) as IsSMS
			,1 as IsSMS
			,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
									left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
								where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
								)--Confirmed for this requirement		 
			,PayRateToCandidate =nullif(convert(varchar,RR.PayRateToCandidate) + '/'+ PT.PayRateTypeText,'')							
			,BillRateFromClient =nullif(convert(varchar,RR.BillRateFromClient) + '/'+ PT.PayRateTypeText,'')
			,CLM.ClientAccountTypeID			
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			LEFT JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			LEFT JOIN RequirementRate RR WITH (NOLOCK) 
				ON RR.RequirementID = RM.RequirementID
			LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) 
				ON PT.PayRateTypeID= RR.PayRateTypeID
			LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
				ON RL.RequirementID = RM.RequirementID
			LEFT JOIN AddressMaster AM WITH (NOLOCK) 
				ON am.AddressID=RL.AddressID
			LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) 
				ON AM.ZIPCodeID=ZM.ZIPCodeID
			LEFT JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID = Ms.UserID
			LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) 
				ON RVM.RequirementID= RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) 
				ON CCT.ClientContactTxnID= RVM.ClientContactTxnID		
			LEFT JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID= RM.ClientID
			LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
				ON Hired.CandidateID = s.CandidateID
		WHERE SS.ActionID =@ActionID 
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


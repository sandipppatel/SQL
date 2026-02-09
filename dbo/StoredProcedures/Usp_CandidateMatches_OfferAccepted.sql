

CREATE PROCEDURE [Usp_CandidateMatches_OfferAccepted]
	/*
Author		: Haresh
Created On	: 28/08/2015
Description	: Usp_CandidateMatches_OfferAccepteddetails...............
Parameters	:
			EXEC  [dbo].[Usp_CandidateMatches_OfferAccepted]
				@PageNo = 1,
				@PageSize = 50,
				@RequirementID=25378
				,@Search =null	
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate	
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =7
	,@RequirementID int =null
	,@Search varchar(255)='""'
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF (@Search='' OR @Search IS NULL)
			BEGIN 
				SET @Search='""'
			END

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT COUNT(S.SelectionID) OVER () TotalCount
			,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,ms.ActionTakenDate
			,SubmittedBy=(Select top 1 um.DisplayUserName from MultipleSelection ms WITH (NOLOCK)
						inner join UserMaster UM WITH (NOLOCK) on  ms.UserID=um.UserID --and um.RoleID=8 
							where SelectionID= S.SelectionID and ms.ActionTaken=3)
			,S.RequirementID
			,S.CandidateID
			,S.SelectionID
			,OAM.OfferAcceptedID
			,HSM.HiringStatusText
			,PayRateToCandidate=COALESCE(convert(varchar,OAM.PayRateToCandidate) + '/','')+ PT.PayRateTypeText 
			,BillRateFromClient=COALESCE(convert(varchar,OAM.BillRateFromClient) + '/','')+ PT.PayRateTypeText
			,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=CM.CandidateID)
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=CM.CandidateID) as IsSMS 
			,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							--Confirmed for this requirement
			 )		 
			
			,Veterans=(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) 
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end	
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 
				ON S.CandidateID = CM.CandidateID
			LEFT JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID = Ms.UserID
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) 
				ON oTxn .MultipleSelectionID= MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
				ON OAM.OfferAcceptedID= oTxn .OfferAcceptedID
			INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) 
				ON HSM.HiringStatusID= OAM.HiringStatusID
			INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) 
				ON PT.PayRateTypeID= OAM.PayRateTypeID
			LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
				ON Hired.CandidateID = s.CandidateID
		WHERE SS.ActionID = @ActionID
			AND MS.ActionTaken=@ActionID
			AND S.RequirementID=@RequirementID		
			AND (
					( @SEARCH <> '""' and 
						(
							CONTAINS((	cm.FirstName,
									cm.LastName,
									cm.Email,
									cm.Home,
									cm.Work,
									cm.Mobile,
									cm.Mobile
							),@SEARCH)
						OR EXISTS						
							(Select 1 from CandidateResume CR WITH (NOLOCK) 
								LEFT JOIN ResumeSkills RS WITH(NOLOCK)	
									ON RS.ResumeID = CR.ResumeID
								LEFT JOIN SkillDetail SD WITH(NOLOCK)
									ON SD.SkillsID = RS.SkillsID
								LEFT JOIN SkillMaster SM WITH(NOLOCK)
									ON 	SM.SkillID = SD.SkillID
									WHERE CONTAINS(SkillName, @SEARCH)
									and CR.CandidateID = CM.CandidateID)
						
						
						OR 						
							CONTAINS(DisplayUserName, @Search )
						)
					)
					OR 
						(
							(@SEARCH = '""' or @SEARCH is null) and 1=1
						)
					)		
		ORDER BY S.SelectionID ASC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


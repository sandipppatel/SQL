

CREATE PROCEDURE [Usp_CandidateMatches_Prospective]
	/*
Author		: Haresh
Created On	: 28/08/2015
Description	: Usp_CandidateMatches_Prospective details...............
Parameters	:
			EXEC  [dbo].[Usp_CandidateMatches_Prospective]
				@PageNo = 1,
				@PageSize = 50,
				@RequirementID=28315
				,@Search =null	
Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate				
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int =2
	,@RequirementID int =null
	,@Search varchar(255)=null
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
			,PayRateToCandidate = 
						 nullif(convert(varchar,PRSM.Amount) + '/'+ PT.PayRateTypeText,'')
			,UM.DisplayUserName AS SubmittedBy
			,CM.CandidateID
			,S.RequirementID
			,S.SelectionID
			,prsM.ProspectiveID	
			,DNC=(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=CM.CandidateID)
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=CM.CandidateID) as IsSMS
			,CallConfirmed=(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							)--Confirmed for this requirement		 
			,Veterans=(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) 
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,IsFrontierCRA = case when FCRA.SelectionID is null and rm.ClientID= 29  then 0 else 1 end
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 
				ON S.CandidateID = CM.CandidateID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			INNER JOIN UserMaster UM WITH (NOLOCK) 
				ON um.UserID = Ms.UserID
			INNER JOIN ProspectiveTXN pTxn WITH (NOLOCK) 
				ON pTxn.MultipleSelectionID= MS.MultipleSelectionID
			INNER JOIN ProspectiveMaster prsM WITH (NOLOCK) 
				ON prsM.ProspectiveID= pTxn.ProspectiveID
			INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) 
				ON PT.PayRateTypeID= prsM.PayRateID
			LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
				ON Hired.CandidateID = s.CandidateID
			LEFT JOIN CandidateCRA FCRA WITH(NOLOCK) 
				ON FCRA.SelectionID = s.SelectionID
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








CREATE PROCEDURE [Usp_CandidateMatches_Assessment_search]
/*
Author		: Sandip Patel
Created On	: 16/12/2015
Description	: CandidateMatches Assessment Searcg details on basis of RequirementID...............
Parameters	:
			EXEC  [dbo].[Usp_CandidateMatches_Assessment_search]
				@PageNo = 1 
				,@PageSize = 50 
				,@ActionID = 1
				,@RequirementID=32687	
				,@SearchString  = ''

Updated By :HARESH KYADA
Updated Date : 08/21/2017
DESC : ADD IsHired for candidate

*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@ActionID int = 1
	,@RequirementID int =null
	,@SearchString Varchar(500) = '""'
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON


		DECLARE @firstRecord INT
		DECLARE @OLat float
				,@OLong float
		DECLARE @DegToRad float = 57.29577951
		SET @firstRecord = (@pageNo - 1) * @pageSize
		--Select   @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)
		IF (@SearchString = '' OR @SearchString IS NULL)
			BEGIN 
				SET @SearchString = '""';
			END
			
		Select @OLat=zm.Latitude
				,@OLong=zm.Longitude 
				from RequirementMaster rm
				INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID=RL.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
				WHERE rm.RequirementID = @RequirementID

Select COUNT(1) OVER () TotalCount, *  from 
(

		SELECT 
			ISNULL(cm.FirstName, '') +' '+ ISNULL(cm.LastName, '') AS CandidateName
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,ms.ActionTakenDate
			,isnull(PM.PriorityText,'--')as PriorityText
			,cs.MinSalary
			,cs.MaxSalary
			,PT.PayRateTypeText
			,case when cs.IsNegotiable=1 then 'Negotiable/Open' end as IsNegotiable
			,UM.DisplayUserName AS SubmittedBy
			,CM.CandidateID
			,S.RequirementID
			,S.SelectionID	
			,concat( ZM.Latitude, ',',ZM.Longitude) as CandidateLoc		
			,concat( @OLat,',',@OLong ) as RequirmentLoc
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=CM.CandidateID) as DNC	
			,(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							--Confirmed for this requirement	
			 )	 
			as CallConfirmed
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)
					   THEN 1 ELSE 0 END
			) as IsCandidateFromCareerSite	
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
		
		left JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID
		left JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CCT.AddressID
		Left JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
		LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID
		LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID
		LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
			ON Hired.CandidateID = CM.CandidateID
		WHERE SS.ActionID = @ActionID 
			AND MS.ActionTaken = @ActionID 
			AND S.RequirementID=@RequirementID			
			and ( (@SearchString = '""' and 1=1)
					OR 
					(
					@SearchString <> '""' and @SearchString is Not NULL  and
					 (Contains((FirstName, LastName, Home, Fax, Mobile, Work, WorkExt,cm.Email),@SearchString)
							OR EXISTS						
								(Select 1 from CandidateResume CR WITH (NOLOCK) 
									LEFT JOIN ResumeSkills RS WITH(NOLOCK)	
										ON RS.ResumeID = CR.ResumeID
									LEFT JOIN SkillDetail SD WITH(NOLOCK)
										ON SD.SkillsID = RS.SkillsID
									LEFT JOIN SkillMaster SM WITH(NOLOCK)
										ON 	SM.SkillID = SD.SkillID
										WHERE CONTAINS(SkillName, @SearchString)
										and CR.CandidateID = CM.CandidateID)
							 OR 
							 CONTAINS(DisplayUserName, @SearchString )
						)
					)
				)
			UNION
			
			SELECT 
			ISNULL(cm.FirstName, '') +' '+ ISNULL(cm.LastName, '') AS CandidateName
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,ms.ActionTakenDate
			,isnull(PM.PriorityText,'--')as PriorityText
			,cs.MinSalary
			,cs.MaxSalary
			,PT.PayRateTypeText
			,case when cs.IsNegotiable=1 then 'Negotiable/Open' end as IsNegotiable
			,UM.DisplayUserName AS SubmittedBy
			,CM.CandidateID
			,S.RequirementID
			,S.SelectionID	
			,concat( ZM.Latitude, ',',ZM.Longitude) as CandidateLoc		
			,concat( @OLat,',',@OLong ) as RequirmentLoc
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=CM.CandidateID) as DNC	
			,(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							--Confirmed for this requirement	
			 )	 
			as CallConfirmed
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)
					   THEN 1 ELSE 0 END
			) as IsCandidateFromCareerSite	
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
		LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
		left JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID
		left JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CCT.AddressID
		Left JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
		LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID
		LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID
		LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
			ON Hired.CandidateID = CM.CandidateID
		WHERE SS.ActionID = @ActionID 
			AND MS.ActionTaken = @ActionID 
			AND S.RequirementID=@RequirementID
				and ( (@SearchString = '""' and 1=1)
					OR 
					(
					@SearchString <> '""' and @SearchString is Not NULL  and
					 (Contains(CR.ResumeContent,@SearchString)
						)
					)
				)
				
		)  mss 
		ORDER BY  ActionTakenDate desc 
		OFFSET @firstRecord rows
		FETCH NEXT @pageSize rows ONLY;
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


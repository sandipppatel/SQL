





CREATE PROCEDURE [Usp_CandidateMatches_Assessment]
	/*
Author		: Haresh
Created On	: 28/08/2015
Description	: CandidateMatches Assessment details...............
Parameters	:
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,500,1,32687,'""'
			
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,50,1,25378,N'DEN'
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,50,1,42872
			
			
Note		:  @RequirementID is compulsory. If RequirementID is null or '' or 0 then No Result is shown.
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,50,1,NULL,'sumit'
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,50,1,33222,null
			EXEC  [dbo].[Usp_CandidateMatches_Assessment] 1,50,1,33663,null
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@ActionID int =1
	,@RequirementID int =null
	,@SEARCH varchar(1000)='""'
	,@FilterByID int =NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF (@SEARCH = '' OR @SEARCH IS NULL)
			BEGIN 
				SET @SEARCH = '""';
			END
		
		IF(@FilterByID=0)
			BEGIN
				Set @FilterByID=NULL
			END
		DECLARE @firstRecord INT
		DECLARE @OLat float
				,@OLong float
		DECLARE @DegToRad float = 57.29577951
		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT @OLat=zm.Latitude
				,@OLong=zm.Longitude 
				FROM RequirementMaster rm
				INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
				INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID=RL.AddressID
				INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
				WHERE rm.RequirementID=@RequirementID



		SELECT COUNT(1) OVER () TotalCount, * from 
		
			(Select 
			ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,ms.ActionTakenDate
			,isnull(PM.PriorityText,'--')as PriorityText
			,PM.PriorityID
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
			--,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=CM.CandidateID) as IsSMS	
			 ,1 as IsSMS	
			,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
			 )	 
			as CallConfirmed	
			,(SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK) 
								inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID
								inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID
								inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID
							where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()
			 )	 
			as PreviousSubmittedConfirmed
			,(select max(FlagID) from candidateflag  WITH (NOLOCK) where flagID in (8,11,14) And CandidateID=S.CandidateID) as CandidateFlagStatus
			,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans		
			--,CF.FlagID AS CandidateFlagStatus
			--,(CASE WHEN CF.FlagID = (SELECT FlagID FROM CandidateFlag WHERE CandidateID = CM.CandidateID AND FlagID IN (8,11,14)) THEN CF.FlagID END) AS CandidateFlagStatus
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,ISNULL(VM.VisaName,' -- ') AS VisaStatus
			,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)
					   THEN 1 ELSE 0 END
			) as IsCandidateFromCareerSite
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
		
		LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID
		LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CCT.AddressID
		LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
		LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID
		LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID
		--LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
		LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
			ON Hired.CandidateID = CM.CandidateID
		LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID
		LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID

		WHERE SS.ActionID =@ActionID 
			AND MS.ActionTaken=@ActionID 
			AND S.RequirementID=@RequirementID
			AND (
				( @SEARCH <> '""' and 
					(CONTAINS((	cm.FirstName,
								cm.LastName,
								cm.Email,
								cm.Home,
								cm.Work,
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
						CONTAINS(DisplayUserName,@SEARCH )					
					 
					)
				)
				OR (@SEARCH = '""' or @SEARCH is null) and 1=1)
					
			Union 
			
			Select 
			ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
			,CM.Home
			,CM.Mobile
			,CM.Fax
			,CM.Work
			,CM.WorkExt
			,ms.ActionTakenDate
			,isnull(PM.PriorityText,'--')as PriorityText
			,PM.PriorityID
			,cs.MinSalary
			,cs.MaxSalary
			,PT.PayRateTypeText
			,case when cs.IsNegotiable=1 then 'Negotiable/Open' end as IsNegotiable
			,UM.DisplayUserName AS SubmittedBy
			,CM.CandidateID
			,S.RequirementID
			,S.SelectionID	
		--	,isnull(round((3959 * ATAN(SQRT(1 - SQUARE(SIN(@OLat / @DegToRad) * SIN(ZM.Latitude / @DegToRad) + COS(@OLat / @DegToRad ) * COS( ZM.Latitude / @DegToRad ) * COS(ABS(Zm.Longitude - @OLong )/@DegToRad))) / (SIN(@OLat / @DegToRad) * SIN(ZM.Latitude / @DegToRad) + COS(@OLat / @DegToRad ) * COS( ZM.Latitude / @DegToRad ) * COS(ABS(Zm.Longitude - @OLong )/@DegToRad)))),2),0) as Distance
			,concat( ZM.Latitude, ',',ZM.Longitude) as CandidateLoc		
			,concat( @OLat,',',@OLong ) as RequirmentLoc
			,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=14 And CandidateID=CM.CandidateID) as DNC
			--,(select max(CandidateFlagID) from candidateflag  WITH (NOLOCK) where flagID=2 And CandidateID=CM.CandidateID) as IsSMS				
			,1 as IsSMS
			--,(select max(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
			--	left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID
			--	inner join TemplateMaster tm WITH (NOLOCK) ON tm.TemplateID=cc.TemplateID
			--		and tm.TemplateTypeID=5
			--		where cct.CandidateID= S.CandidateID
			--			and cct.RequirementID=s.RequirementID)as CallConfirmed
			,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK) 
								left join CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID				
							where cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID 
							--and cc.TemplateID in(18)--Confirmed for this requirement	
			 )	 
			as CallConfirmed	
			,(SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK) 
								inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID
								inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID
								inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID
							where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()
			 )	 
			as PreviousSubmittedConfirmed
			,(select max(FlagID) from candidateflag  WITH (NOLOCK) where flagID in (8,11,14) And CandidateID=S.CandidateID) as CandidateFlagStatus
			,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans
			--,CF.FlagID AS CandidateFlagStatus
			--,(CASE WHEN CF.FlagID = (SELECT FlagID FROM CandidateFlag WHERE CandidateID = CM.CandidateID AND FlagID IN (8,11,14)) THEN CF.FlagID END) AS CandidateFlagStatus
			,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
			,ISNULL(VM.VisaName,' -- ') AS VisaStatus
			,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)
					   THEN 1 ELSE 0 END
			) as IsCandidateFromCareerSite
		FROM Selection S WITH (NOLOCK)
		INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
		Left Join CandidateResume CR WITH(NOLOCK) ON CR.CandidateID = CM.CandidateID
		LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID
		LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID=CCT.AddressID
		LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
		LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID
		LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID
		LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID
		--LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
		--LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID
		--LEFT JOIN ResumeSkills RSs WITH(NOLOCK) ON RSs.ResumeID = CR.ResumeID
		--LEFT JOIN SkillDetail SD WITH(NOLOCK) ON SD.SkillsID = Rss.SkillsID
		--LEFT JOIN SkillMaster SM WITH(NOLOCK) ON SM.SkillID = SD.SkillID
		LEFT JOIN vw_HiredCandidateList Hired WITH(NOLOCK) 
			ON Hired.CandidateID = CM.CandidateID
		LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID
		LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID
		WHERE SS.ActionID =@ActionID 
			AND MS.ActionTaken=@ActionID 
			AND S.RequirementID=@RequirementID
			AND (
				( @SEARCH <> '""' and 
					(CONTAINS( CR.ResumeContent,@SEARCH)
					)
				)
				OR (@SEARCH = '""' or @SEARCH is null) and 1=1)					
				
		)mmss 
			where isnull(mmss.PreviousSubmittedConfirmed,0)>=case when @FilterByID is not null then mmss.PreviousSubmittedConfirmed
			else 0 end
		  		
		ORDER BY 
			CASE WHEN mmss.PriorityID = 1 and (CallConfirmed is null OR CallConfirmed = 0) THEN mmss.PriorityID
				WHEN  mmss.PriorityID = 1 and CallConfirmed >0 then 
									mmss.CallConfirmed
				WHEN mmss.PriorityID <> 1 then mmss.PriorityID 
				end, mmss.ActionTakenDate desc Offset @firstRecord rows
			
			


		FETCH NEXT @pageSize rows ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


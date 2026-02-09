
CREATE PROCEDURE [Usp_CandidateMatches_Count]
	/*
Author		: Haresh
Created On	: 27/08/2015
Description	: CandidateMatches Assessment details...............
Parameters	:
			EXEC  [dbo].[Usp_CandidateMatches_Count] 33226		
			EXEC  [dbo].[Usp_CandidateMatches_Count] 28441		
*/
--Declare	
@RequirementID int =NULL
	,@Search varchar(1000)='""'
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @Search='' OR @Search IS NULL
			BEGIN 
				SET @Search='""'
			END

		;with tmp as (
	SELECT     isnull(S.RequirementID, 0)as RequirementID,
               count(CASE ss.ActionID
                      WHEN 1 
                      THEN ss.ActionID
                      END) AS 'Assessment',
               count(CASE ss.ActionID
                      WHEN 2 
                      THEN ss.ActionID
                      END) AS 'Prospective',
               count(CASE WHEN ss.ActionID=3 and SM.SubmissionStatus=2
                      THEN ss.ActionID
                      END) AS 'Submission',
			   count(CASE WHEN ss.ActionID=3 and SM.SubmissionStatus=1
                      THEN ss.ActionID
                      END) AS 'ReadyToSubmit',
               count(CASE ss.ActionID
                      WHEN 4 
                      THEN ss.ActionID
                      END) AS 'Shortlisted',
               count(CASE ss.ActionID
                      WHEN 5
                      THEN ss.ActionID
                      END) AS 'Interview',
               count(CASE ss.ActionID
                      WHEN 6
                      THEN ss.ActionID
                      END) AS 'OfferReceived',
               count(CASE ss.ActionID
                      WHEN 7
                      THEN ss.ActionID
                      END) AS 'OfferAccepted',
               count(CASE ss.ActionID
                      WHEN 8
                      THEN ss.ActionID
                      END) AS 'NotSubmitted',
               count(CASE ss.ActionID
                      WHEN 9
                      THEN ss.ActionID
                      END) AS 'Rejected',
               count(CASE ss.ActionID
                      WHEN 10
                      THEN ss.ActionID
                      END) AS 'Withdraw',
				 count(CASE
                      WHEN  ss.ActionID=1 and cct.CandidateID is not null and cct.RequirementID is not null
                      THEN ss.ActionID
                      END) AS 'CallCount'
            from SingleSelection SS WITH(NOLOCK)
				inner join MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID=SS.SelectionID
					and ss.ActionID=Ms.ActionTaken
				inner join Selection S  WITH(NOLOCK) ON S.SelectionID=sS.SelectionID
				inner join CandidateMaster CM WITH(NOLOCK) ON cm.CandidateID=s.CandidateID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON SS.actionID=AM.ActionID
				LEFT OUTER JOIN UserMaster UM  WITH(NOLOCK) ON UM.UserID = MS.UserID
				LEFT OUTER Join CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID 	
 				left outer join  (Select distinct CandidateID,RequirementID
								from CandidateCallConversationTxn)cct				
				on s.RequirementID=cct.RequirementID and cct.CandidateID=s.CandidateID
						
				where s.RequirementID=@RequirementID
				--AND NOT EXISTS ( 
				--		SELECT 1 FROM vw_HiredCandidateList hc WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)
				AND (
				( @SEARCH <> '""' and 
					(CONTAINS((	cm.FirstName,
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
						 CONTAINS(DisplayUserName, @Search)
					OR	
						Contains(CR.ResumeContent,@Search)	 
					)
				)
				OR (@SEARCH = '""' or @SEARCH is null) and 1=1)
				--and ((SS.ActionID = 3 and SM.SubmissionStatus=2) or 
				--	(SS.ActionID<>3 and 1=1))
				group by 
				S.RequirementID
			
			)
			select	rm.RequirementID
					,RM.RequirementCode
					,isnull(RM.PositionsOpened,0)as PositionsOpened
					,isnull(rm.Slots,0)as Slots
					,cm.ClientName as Client
					,BillRateFromClient =nullif(convert(varchar,RR.BillRateFromClient) + '/'+ PT.PayRateTypeText,'') 
					,jm.JobTitleText as JobTitle
					,ZCM.ZIPCode
					,COALESCE(CT.CityName + ',','')+ COALESCE(SM.StateShortName + ',','') as Location
					,isnull(tt.Submission,0)as  ActualSubmission
					,StatusM.StatusName
					,RM.ClientID
					,IsPipeline=ISNULL((Select top 1 IsActive from 
								RequirementPipelineTxn rpt
								where rpt.PipeLinedRequirementID=@RequirementID
								order by CreatedDate desc
								),0)

					,isnull(tt.Assessment,0)as Assessment
					,isnull(tt.Prospective,0)as Prospective
					,isnull(tt.Submission,0)as Submission
					,isnull(tt.ReadyToSubmit,0)as ReadyToSubmit
					
					,isnull(tt.Shortlisted,0)as Shortlisted
					,isnull(tt.Interview,0)as Interview
					,isnull(tt.OfferReceived,0)as OfferReceived
					,isnull(tt.OfferAccepted,0)as OfferAccepted
					,isnull(tt.NotSubmitted,0)as NotSubmitted
					,isnull(tt.Rejected,0)as Rejected
					,isnull(tt.Withdraw,0)as Withdraw
					,isnull(tt.CallCount,0)as CallCount
					,WithoutRegisteredTotal=(SELECT  Count(1) 
							FROM RCICandidate RCC WITH(NOLOCK) 
								INNER JOIN RCICandidateTxn rTxn WITH(NOLOCK) on rcc.RCICandidateID=rTxn.RCICandidateID
							where rTxn.RequirementID=RM.RequirementID)						
					 from tmp tt
				right join RequirementMaster RM WITH(NOLOCK)
					on RM.RequirementID=tt.RequirementID
				inner join ClientMaster CM WITH(NOLOCK)
					on cm.ClientID=RM.ClientID
				inner join RequirementStatusTxn  rsTxn WITH(NOLOCK)
					on rsTxn.RequirementID=RM.RequirementID
				inner join StatusMaster StatusM WITH(NOLOCK)
					on StatusM.StatusID=rsTxn.StatusID

				inner join JobTitleMaster JM WITH(NOLOCK)
					on jm.JobTitleID=RM.JobTitleID
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) 
					ON RM.RequirementID = RL.RequirementID
				LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)
					ON RL.AddressID = AM.AddressID
				LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) 
					ON AM.ZIPCodeID = ZCM.ZIPCodeID
				LEFT OUTER JOIN CityMASter CT WITH (NOLOCK) 
					ON CT.CityID = ZCM.CityID
				LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) 
					ON SM.StateID = CT.StateID	
				LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
					ON RM.RequirementID = RR.RequirementID
				LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) 
					ON PT.PayRateTypeID= RR.PayRateTypeID
				where rm.RequirementID=@RequirementID	
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


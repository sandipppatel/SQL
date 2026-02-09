


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Veterans_Matches_Count]
/*
	Author		:	Haresh 
	Created date:	21-03-2017
	Description	:	Requirement OR Candidate 
					Count the communication for case worker cand view 
					only veterans candidate (SP candidate not included)
					Flag =1 on Requirement Level
					flag=2 on Candidate Level
 	Parameters	:	EXEC	 [dbo].[usp_Veterans_CountReport] 
						@Flag =1, 
						@ID  = 33225
*/
	(
	@Flag INT = NULL
	,@ID INT = NULL
	)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		
		IF (@Flag = 1)
		BEGIN
			-- for requirement Inbox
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
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID 	
 				left outer join  (Select distinct CandidateID,RequirementID
								from CandidateCallConversationTxn)cct				
				on s.RequirementID=cct.RequirementID and cct.CandidateID=s.CandidateID
				where s.RequirementID=@ID
				AND s.CandidateID IN(SELECT candidateID from CandidatePortal with(nolock) where PortalNameID=12)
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
					,Outbox=(SELECT COUNT(1)
							FROM EmailToCandidate etc WITH(NOLOCK)
								INNER JOIN EmailToCandidateTxn ETXN WITH(NOLOCK) 
									ON ETXN.EmailToCandidateID=etc.EmailToCandidateID
								INNER JOIN UserMaster UM WITH(NOLOCK) 
									ON UM.UserID = etc.UserID
							WHERE etc.RequirementID=@ID
							AND ETXN.CandidateID IN(SELECT candidateID from CandidatePortal with(nolock) where PortalNameID=12)
					)
					,Inbox=(SELECT COUNT(1)
							FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
								INNER JOIN EmailReceiveFromSvcRequirement rvcRe WITH (NOLOCK) 
									ON rvcRe.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
								INNER JOIN EmailReceiveFromSvcCandidate ERC WITH (NOLOCK) 
									ON ERC.EmailReceiveFromSvcID=RVC.EmailReceiveFromSvcID
							WHERE rvcRe.RequirementID = @ID
								AND EmailFrom <> 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'
								AND ERC.CandidateID IN(SELECT candidateID from CandidatePortal with(nolock) where PortalNameID=12)
							)
					,PhoneCount=(SELECT COUNT(1)  AS PhoneCount
								 FROM CallConversation cc WITH(NOLOCK)
			 
								INNER JOIN CandidateCallConversationTxn ccTxn WITH(NOLOCK)
									ON ccTxn.CallConversationID=cc.CallConversationID
								INNER JOIN CandidateMaster cm WITH(NOLOCK)
									ON cm.CandidateID=ccTxn.CandidateID
								INNER JOIN UserMaster um WITH(NOLOCK)
									ON um.UserID=ccTxn.UserID
								WHERE ccTxn.RequirementID=@ID 
									AND ccTxn.CandidateID IN(SELECT candidateID from CandidatePortal with(nolock) where PortalNameID=12)
								)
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
				where rm.RequirementID=@ID	

		END
	ELSE IF (@Flag = 2)
		BEGIN
			
	
;with tmp as (
		SELECT     isnull(S.CandidateID, 0)as CandidateID,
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
                      END) AS 'Withdraw'
            from SingleSelection SS WITH(NOLOCK)
				inner join MultipleSelection MS WITH(NOLOCK)
					on Ms.SelectionID=SS.SelectionID
					and ss.ActionID=Ms.ActionTaken
				inner join Selection S  WITH(NOLOCK)
					on S.SelectionID=sS.SelectionID
				inner join RequirementMaster RM  WITH(NOLOCK)
					on RM.RequirementID=S.RequirementID
				inner join ClientMaster CLM  WITH(NOLOCK)
					on CLM.ClientID=Rm.ClientID
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID 						
				where s.CandidateID=@ID					
			group by 
				S.CandidateID
			)

			select	CM.CandidateID
					,CM.Email
					,CM.ProfileUpdatedOn
					,CM.Work
					,CM.Mobile
					,COALESCE(CM.FirstName+' ', '') +COALESCE(CM.LastName ,'')as Candidate
					,COALESCE(CT.CityName + ',','')+ COALESCE(SM.StateShortName + ',','')+COALESCE(ZCM.ZIPCode+ ',','') as Location
					,(Select top 1 CreatedDate from CandidateResume  WITH(NOLOCK) where CandidateID=CM.CandidateID) as CreatedDate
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
					,(select max(CandidateFlagID) from candidateflag where flagID=14 And CandidateID=tt.CandidateID) as DNC
					,OutboxCount=(SELECT COUNT(1) 
								FROM EmailToCandidate etc with(nolock)
									INNER JOIN EmailToCandidateTxn ETXN WITH(NOLOCK) 
										ON ETXN.EmailToCandidateID=etc.EmailToCandidateID
									INNER JOIN UserMaster UM WITH(NOLOCK) 
										ON UM.UserID = etc.UserID
								where ETXN.CandidateID=@ID
							)
					,InboxCount=(SELECT COUNT(1)
								FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
									INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
								WHERE rvcCan.CandidateID = @ID
							)
					,PhoneCount=(SELECT COUNT(1) 
								 FROM CallConversation cc WITH(NOLOCK)
								INNER JOIN CandidateCallConversationTxn ccTxn WITH(NOLOCK)
									ON ccTxn.CallConversationID=cc.CallConversationID
								INNER JOIN RequirementMaster rm WITH(NOLOCK)
									ON rm.RequirementID=ccTxn.RequirementID
								INNER JOIN UserMaster um WITH(NOLOCK)
									ON um.UserID=ccTxn.UserID
								WHERE ccTxn.CandidateID=@ID
							)


					,Hired=(SELECT COUNT(0)
							FROM dbo.Selection AS S WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
							INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
 							INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
							inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID
							INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							left JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							WHERE SS.ActionID = 7
								AND Ms.actionTaken = 7
								AND OAM.HiringStatusID = 2
								AND s.CandidateID=@ID)
					 from tmp tt
				right join CandidateMaster CM WITH(NOLOCK)
					on CM.CandidateID=tt.CandidateID
				LEFT OUTER JOIN CandidateContactTxn CCL WITH (NOLOCK) 
					ON CM.CandidateID = CCL.CandidateID
				LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)
					ON CCL.AddressID = AM.AddressID
				LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) 
					ON AM.ZIPCodeID = ZCM.ZIPCodeID
				LEFT OUTER JOIN CityMASter CT WITH (NOLOCK) 
					ON CT.CityID = ZCM.CityID
				LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) 
					ON SM.StateID = CT.StateID
				where CM.CandidateID=@ID	

			
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


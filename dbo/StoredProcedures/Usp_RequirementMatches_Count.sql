
CREATE PROCEDURE [Usp_RequirementMatches_Count]
	/*
Author		:Nikita
Created On	:28/08/2015
Description	:RequirementMatches Header Details...............
Parameters	:EXEC  [dbo].[Usp_RequirementMatches_Count]
				@CandidateID=173	
				,@ClientAccountTpyeID  =1	
*/
	@CandidateID int =null
	,@ClientAccountTpyeID int =1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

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
				where s.CandidateID=@CandidateID
					--and CLM.ClientAccountTypeID=@ClientAccountTpyeID
					--and ((SS.ActionID = 3 and SM.SubmissionStatus=2) or 
					--(SS.ActionID<>3 and 1=1))
			group by 
				S.CandidateID--,CLM.ClientAccountTypeID
			 
			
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
					,IsHired=case when Hired.CandidateID>0 then 1 else 0 end
					,ISNULL(VM.VisaName,' -- ') AS VisaStatus
				from tmp tt
					RIGHT JOIN CandidateMaster CM WITH(NOLOCK)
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
					LEFT JOIN vw_HiredCandidateList Hired WITH (NOLOCK) 
						ON Hired.CandidateID= CM.CandidateID
					LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID
					LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID
				WHERE CM.CandidateID=@CandidateID					
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


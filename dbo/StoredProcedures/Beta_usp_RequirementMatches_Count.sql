CREATE PROCEDURE [Beta_usp_RequirementMatches_Count]
	/*
Author		:Haresh Kyada
Created On	:11/20/2018
Description	:RequirementMatches Header Details...............
Parameters	:EXEC  [dbo].[Beta_usp_RequirementMatches_Count]
				@CandidateID=28058					
				,@CompanyID=1	
*/
--Change History     
--SR.No       Name             Date                   Reason    
--1		   Brijesh Dixit	  20-Jan-2025			 CAB 11220	
--2			Brijesh Dixit	   3-Jan-2025   		CAB 11220 - enhancement
@CandidateID INT =NULL
,@CompanyID TINYINT=1
,@userID INT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
				inner join UserPermission UM WITH(NOLOCK)
					ON UM.PermissionID=P.PermissionID 
			 WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID


			;WITH tmp AS (
		SELECT     ISNULL(S.CandidateID, 0)as CandidateID,
               COUNT(CASE ss.ActionID
                      WHEN 1 
                      THEN ss.ActionID
                      END) AS 'Assessment',
               COUNT(CASE WHEN actionID=2 OR (SM.SubmissionStatus=1 AND sm.IsRTS=1 AND INS.ResumeStatus IS NULL)OR( INS.ResumeStatus=4 AND SM.SubmissionID IS NOT NUll)
						THEN 2
                      END) AS 'Prospective',
               COUNT(CASE WHEN ss.ActionID=3 and SM.SubmissionStatus=2
                      THEN ss.ActionID
                      END) AS 'Submission',
			   COUNT(CASE WHEN ss.ActionID=3 and SM.SubmissionStatus=1 AND ins.ResumeStatus IS NOT NULL
                      THEN ss.ActionID
                      END) AS 'ReadyToSubmit',
               COUNT(CASE ss.ActionID
                      WHEN 4 
                      THEN ss.ActionID
                      END) AS 'Shortlisted',
               COUNT(CASE ss.ActionID
                      WHEN 5
                      THEN ss.ActionID
                      END) AS 'Interview',
               COUNT(CASE ss.ActionID
                      WHEN 6
                      THEN ss.ActionID
                      END) AS 'OfferReceived',
               COUNT(CASE ss.ActionID
                      WHEN 7
                      THEN ss.ActionID
                      END) AS 'OfferAccepted',
               count(CASE ss.ActionID
                      WHEN 8
                      THEN ss.ActionID
                      END) AS 'NotSubmitted',
               COUNT(CASE ss.ActionID
                      WHEN 9
                      THEN ss.ActionID
                      END) AS 'Rejected',
               COUNT(CASE ss.ActionID
                      WHEN 10
                      THEN ss.ActionID
                      END) AS 'Withdraw'
            from SingleSelection SS WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID=SS.SelectionID
						AND ss.ActionID=Ms.ActionTaken
				LEFT JOIN(
					SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID 
						FROM IntensityDetailSelection WITH (NOLOCK) 
						GROUP BY SelectionID
					) as Reviews on Reviews.SelectionID=SS.SelectionID
					LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK) 
						ON ins.IntensityDetailID=Reviews.IntensityDetailID	
				
				inner join Selection S  WITH(NOLOCK)
					on S.SelectionID=sS.SelectionID
				inner join RequirementMaster RM  WITH(NOLOCK)
					on RM.RequirementID=S.RequirementID
				inner join ClientMaster CLM  WITH(NOLOCK)
					on CLM.ClientID=Rm.ClientID
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) 
					ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) 
				ON SM.SubmissionID=sTxn.SubmissionID 						
				WHERE s.CandidateID=@CandidateID AND s.CompanyID=@CompanyID
				AND ((@Inhouse>0 AND 1=1)
					OR( @Inhouse=0 AND 
					(RM.ClientID<>@InHouseClientID
				OR (RM.RequirementID IN (
				(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID AND a.IsRequirementAssignedActive=1)
					union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID
					union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)
				))))
			GROUP BY 
				S.CandidateID
			 
			
			)

			SELECT	CM.CandidateID
					,CM.Email
					,CM.ProfileUpdated
					,CM.Work
					,CM.Mobile
					,cm.Home
					,cm.CandidateName
					,cm.MainAddress
					,cm.ZIPCode
					,cm.CreatedDate
					,Assessment=ISNULL(tt.Assessment,0)
					,Prospective=ISNULL(tt.Prospective,0)
					,Submitted=STR(ISNULL(tt.Submission,0))+'/'+STR(ISNULL(tt.ReadyToSubmit,0))
					,Shortlisted=ISNULL(tt.Shortlisted,0)
					,Interview=ISNULL(tt.Interview,0)
					,OfferReceived=ISNULL(tt.OfferReceived,0)
					,OfferAccepted=ISNULL(tt.OfferAccepted,0)
					,NotSubmitted=ISNULL(tt.NotSubmitted,0)
					,Rejected=ISNULL(tt.Rejected,0)
					,Withdraw=ISNULL(tt.Withdraw,0)					
					,VisaName=ISNULL(CM.VisaName,' -- ')
					,CandidateFlagStatus=Cf.CandidateID
					,IsHired=case when Hired.CandidateID>0 then 1 else 0 end ,
			 Flags.UnSubscribedSMS
				from tmp tt
					RIGHT JOIN Beta_vw_Candidate_All_Detail CM WITH(NOLOCK)
						ON CM.CandidateID=tt.CandidateID
					LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) 
						ON CF.CandidateID = CM.CandidateID
						LEFT JOIN Beta_vw_Candidate_Flags Flags ON Flags.CandidateID=CM.CandidateID 
					LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK) 
						ON Hired.CandidateID = CM.CandidateID
				WHERE CM.CandidateID=@CandidateID
					AND CM.CompanyID=@CompanyID					
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO


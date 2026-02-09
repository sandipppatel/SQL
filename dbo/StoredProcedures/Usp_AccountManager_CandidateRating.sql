CREATE PROCEDURE [Usp_AccountManager_CandidateRating] 
/*
	Author		:	Haresh 
	Created date:	05/10/2015
	Description :	List of Candidate Rating...
 	Parameters	:	EXEC [dbo].[Usp_AccountManager_CandidateRating]
						@PageNo = 1,
						@PageSize = 500,
						@StartDate = N'2015-06-01',
						@EndDate = N'2015-08-31'
*/
(
	@PageNo INT=1,
	@PageSize INT=10,
	@FilterBy int=0,
	@UserID int=0,  
	@ClientID int=0,
	@ActionID int =0,
	@StartDate varchar(20)=null,
	@EndDate varchar(20)=null)
	
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(month, - 6, getdate())
			END

		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE()
			END


		declare  @firstRecord int	
		SET @firstRecord = (@pageNo - 1) * @pageSize  

			SELECT	RM.RequirementID
					,CC.CandidateID
					,ms.ActionTakenDate
					,STUFF((SELECT ', ' + DisplayUserName
							FROM RequirementAssignTxn WITH (NOLOCK)
								INNER JOIN UserMaster WITH (NOLOCK) ON usermaster.UserID = RequirementAssignTxn.UserID
								WHERE RequirementID = s.RequirementID
									AND IsRequirementAssignedActive = 1
								FOR XML PATH(''),TYPE
							).value('.', 'VARCHAR(300)'), 1, 2, ' ') AS RecruiterName
					,isNull(CC.FirstName, '') + ' ' + isNull(CC.LastName, '') AS Consultant
					,Rm.RequirementCode AS JobCode
					,CMa.CityName + ',' + SMa.StateShortName + ',' + ZM.ZIPCode AS Location
					,RM.RequirementOpenDate
					,RD.ReOpenDate
					,CM.ClientName AS Client
					,JTM.JobTitleText
					,ACname.DisplayUserName AS AccountManagerName
					,AM.ActionName AS CurrentStatus
					,CASE WHEN ss.ActionID = 3
						THEN (select max(SC.SubmissionComment) from SubmissionComment SC WITH (NOLOCK) where SC.SubmissionID=SM.SubmissionID)
					 WHEN ss.ActionID = 4
						THEN (Select max(ShortM.ShortlistedStatusComment) from  ShortlistedMaster ShortM WITH (NOLOCK) Where ShortM.MultipleSelectionID = MS.MultipleSelectionID)
					 WHEN ss.ActionID = 5
						THEN (SELECT Max('Result :' + irm.InterviewResultText) AS ResultText
							FROM InterviewMaster im WITH (NOLOCK)
								INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON im.InterviewID = iTxn.InterviewID
								INNER JOIN InterviewResultMaster irm WITH (NOLOCK) ON im.InterviewResultID = irm.InterviewResultID
								where   im.InterviewAppeal = 2 AND iTxn.MultipleSelectionID = MS.MultipleSelectionID)
					 WHEN ss.ActionID = 6
						THEN ORM.OfferReceivedComment
					 WHEN ss.ActionID = 7
						THEN OAM.Comment
					 WHEN ss.ActionID = 8
						THEN (select max(NSM.NotSubmittedComment) FROM NotSubmittedMaster NSM WITH (NOLOCK)
							Where NSM.MultipleSelectionID = MS.MultipleSelectionID)
					 WHEN ss.ActionID = 9
						THEN (select max(RM.RejectedComment) FROM RejectedMaster RM WITH (NOLOCK)
							Where RM.MultipleSelectionID = MS.MultipleSelectionID)
					 WHEN ss.ActionID = 10
						THEN (select max(WM.WithdrawComment) FROM WithdrawMaster WM WITH (NOLOCK)
							Where WM.MultipleSelectionID = MS.MultipleSelectionID)
						ELSE ''
					 END AS Comment
					,CASE WHEN ss.ActionID = 3
						THEN (	SELECT AccountManagerComment
								FROM SubmissionAccountManagerComment SubAC WITH (NOLOCK)
								WHERE SubAC.SubmissionID = SM.SubmissionID)					
					
						ELSE ''
					 END AS AcctManagerComment
					,CASE WHEN (SELECT Count(1)
							FROM ExperienceJobTitle ejt WITH (NOLOCK)
							INNER JOIN ExperienceDetail ed WITH (NOLOCK) ON ejt.ExperienceDetailID = ed.ExperienceDetailID
							INNER JOIN ResumeExperiences re WITH (NOLOCK) ON ed.ExperiencesID = re.ExperiencesID
							INNER JOIN CandidateResume cr WITH (NOLOCK) ON re.ResumeID = cr.ResumeID
							WHERE cr.CandidateID = cc.CandidateID
							) = 0
						THEN 'Desired JobTitle'
					 END AS MissingJobTitle
					,CASE WHEN (SELECT Count(CandidateID)
							FROM CandidateReference WITH (NOLOCK)
							WHERE IsRefChecked = 1
								AND CandidateID = cc.CandidateID
							) = 0
						THEN 'Reference'
					 END AS MissingRef
					,CASE WHEN ms.ActionTaken = 2
						THEN pm.Amount
					 WHEN (ms.ActionTaken IN (3,4,5))
						THEN sm.BillRateFromClient
					 WHEN ms.ActionTaken = 6
						THEN ORI.BillRateFromClient
					 WHEN ms.ActionTaken = 7
						THEN OAM.BillRateFromClient
					 ELSE 
						Req.BillRateFromClient
					 END AS BillRateFromClient
					,CASE WHEN ms.ActionTaken = 2
						THEN pm.Amount
					 WHEN (ms.ActionTaken IN (3,4,5))
						THEN sm.PayRateToCandidate
					 WHEN ms.ActionTaken = 6
						THEN ORI.PayRateToCandidate
					 WHEN ms.ActionTaken = 7
						THEN OAM.PayRateToCandidate
					 ELSE 
						Req.PayRateToCandidate
					 END AS PayRateToCandidate
					,CCT.ClientContactName AS VMSManager
					,isnull(tblConsultantRating.ConsultantRating, 0) AS ConsultantRating
					,COUNT(1) OVER () AS TotalCount
			FROM SingleSelection ss WITH (NOLOCK)
			INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = ss.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID
				AND MS.ActionTaken = SS.ActionID
			INNER JOIN CandidateMaster cc WITH (NOLOCK) ON cc.CandidateID = s.CandidateID
			INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
			LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
			LEFT OUTER JOIN UserMaster RCname WITH (NOLOCK) ON RCname.UserID = ms.UserID
			LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
			LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
			LEFT OUTER JOIN AddressMaster AMS WITH (NOLOCK) ON AMS.AddressID = RL.AddressID
			LEFT OUTER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AMS.ZIPCodeID
			LEFT OUTER JOIN CityMaster CMa WITH (NOLOCK) ON CMa.CityID = ZM.CityID
			LEFT OUTER JOIN StateMaster SMa WITH (NOLOCK) ON SMa.StateID = Cma.StateID

			LEFT OUTER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID= MS.MultipleSelectionID 	AND MS.ActionTaken = SS.ActionID
			LEFT OUTER JOIN ProspectiveMaster pm WITH (NOLOCK) ON pm.ProspectiveID = pTxn.ProspectiveID
	
			LEFT OUTER JOIN  SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID=Ms.MultipleSelectionID AND MS.ActionTaken = SS.ActionID
			LEFT OUTER JOIN  SubmissionMaster sm WITH (NOLOCK) ON sm.SubmissionID = sTxn.SubmissionID

	
			LEFT OUTER JOIN OfferReceivedTXN oTxn WITH (NOLOCK) ON oTxn.MultipleSelectionID = MS.MultipleSelectionID AND MS.ActionTaken = SS.ActionID
			LEFT OUTER JOIN OfferReceivedInformation ORI WITH (NOLOCK) ON ORI.OfferReceivedID = oTxn.OfferReceivedID
			LEFT OUTER JOIN OfferReceivedMaster ORM WITH (NOLOCK) ON ORM.OfferReceivedID = oTxn.OfferReceivedID
	
			LEFT OUTER JOIN  OfferAcceptedTXN oATxn WITH (NOLOCK) ON oATxn.MultipleSelectionID = MS.MultipleSelectionID AND MS.ActionTaken = SS.ActionID
			LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID=oATxn.OfferAcceptedID


			LEFT OUTER JOIN (
				SELECT CandidateID
					,count(1) ConsultantRating
				FROM CandidateRating WITH (NOLOCK)
				GROUP BY CandidateID
				) tblConsultantRating ON tblConsultantRating.CandidateID = s.CandidateID


			LEFT OUTER JOIN (
				SELECT RequirementID
					,MAX(BillRateFromClient) BillRateFromClient
					,MAX(PayRateToCandidate) PayRateToCandidate
				FROM RequirementRate WITH (NOLOCK)
				GROUP BY RequirementID
				) Req ON Req.RequirementID = rm.RequirementID
			WHERE ms.ActionTakenDate BETWEEN @StartDate AND @EndDate
					AND (Ms.ActionTaken=(case when @ActionID!=0 then @ActionID else Ms.ActionTaken end)
						AND Ms.ActionTaken >=3)
					AND ((@FilterBy = 2 and RUT.AccountManager =  case when (@UserID is null OR @UserID = 0) then RUT.AccountManager  else @UserID end )
												OR 
												(@FilterBy = 3 and RM.ClientID =  case when (@ClientID is null OR @ClientID =0) then RM.ClientID  else @ClientID end )
												OR 
												(@FilterBy=1 and ms.UserID = case when  (@UserID is null OR @UserID = 0)  then ms.UserID else @UserID end )
												OR
												(@FilterBy not in(1,2,3) and 1=1))

			ORDER BY ss.SingleSelectionID OFFSET @firstRecord Rows

			FETCH NEXT @pageSize Rows ONLY
			OPTION (RECOMPILE);

		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO


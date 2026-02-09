CREATE PROCEDURE [Beta_usp_GetAll_CandidateRating] 
--	Author		:	Haresh 
--	Created date:	05/10/2019
--	Description :	List of Candidate Rating...
--  EXEC Beta_usp_GetAll_CandidateRating  1,20,0,334,0,NULL,NULL,'ClientName',0,1
(
@PageNo INT=1,
@PageSize INT=10,
@ClientID INT=0,
@UserID INT=0,  
@ActionID INT =0,
@StartDate VARCHAR(20)=NULL,
@EndDate VARCHAR(20)=NULL,
@OrderBy VARCHAR(20)='ClientName',
@SortBy BIT=0,
@CompanyID TINYINT=0
)
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @FilterBy INT=0,@RoleID INT=0

		SELECT @RoleID=RoleID FROM UserRoles WITH(NOLOCK) 
			WHERE UserID=@UserID AND CompanyID=@CompanyID AND RoleID=2 --AM Role
		IF @RoleID=2 
			BEGIN
				SET @FilterBy=2
			END
		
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
					,CONCAT(CC.FirstName,' ',CC.LastName) AS CandidateName
					,AMS.BaseAddress AS ConsultantAddress
					,Rm.RequirementCode
					,AMS.BaseAddress AS WorkLocation
					,RM.RequirementOpenDate
					,RD.ReOpenDate
					,CM.ClientName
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
			LEFT JOIN CandidateContactTxn CandTxn WITH (NOLOCK) ON CandTxn.CandidateID = s.CandidateID
			LEFT JOIN Beta_vw_AddressDetail CandADD WITH (NOLOCK) ON CandADD.AddressID = CandTxn.AddressID

			INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
			LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
			LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID			
			LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
			LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
			LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = SS.ActionID
			LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
			LEFT OUTER JOIN Beta_vw_AddressDetail AMS WITH (NOLOCK) ON AMS.AddressID = RL.AddressID
			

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
			WHERE
			Ms.CompanyID=@CompanyID
				AND  ms.ActionTakenDate BETWEEN @StartDate AND @EndDate
				AND (Ms.ActionTaken=(CASE WHEN @ActionID!=0 THEN @ActionID ELSE Ms.ActionTaken END) 
					AND Ms.ActionTaken >=3)
				AND RM.ClientID =  CASE WHEN (@ClientID IS NULL OR @ClientID =0) THEN RM.ClientID  ELSE @ClientID END

				AND ((@FilterBy = 2 and RUT.AccountManager =  case when (@UserID is null OR @UserID = 0) then RUT.AccountManager  else @UserID end )												
												OR 
												(@FilterBy=1 and ms.UserID = case when  (@UserID is null OR @UserID = 0)  then ms.UserID else @UserID end )
												OR
												(@FilterBy not in(1,2) and 1=1))

			ORDER BY 
			CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 0
					THEN RM.RequirementCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 1
					THEN RM.RequirementCode
				END DESC
			,CASE 
				WHEN @OrderBy = 'CandidateName'
					AND @SortBy = 0
					THEN Cc.FirstName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CandidateName'
					AND @SortBy = 1
					THEN Cc.FirstName
				END DESC 
			,CASE 
				WHEN @OrderBy = 'client'
					AND @SortBy = 0
					THEN CM.ClientName
				END ASC
			,CASE 
				WHEN @OrderBy = 'client'
					AND @SortBy = 1
					THEN CM.ClientName
				END DESC 	
			,CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 0
					THEN RD.CreatedDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 1
					THEN RD.CreatedDate
				END DESC
			 OFFSET @firstRecord Rows

			FETCH NEXT @pageSize Rows ONLY
			OPTION (RECOMPILE);

		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END

GO


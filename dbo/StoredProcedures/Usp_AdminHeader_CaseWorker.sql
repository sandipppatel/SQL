CREATE PROCEDURE [Usp_AdminHeader_CaseWorker] 
/*
Author		: Haresh.
Updated On	: 21/03/2017
Description	: Get detail of Admin Header...
Parameters	: 
			 Exec [Usp_AdminHeader_CaseWorker] @Mode   = 3
					,@LocationID   = 1
					,@StartDate   = '2017-01-01'
					,@EndDate   = '2017-08-26'
MODIFIED BY	: Sandip patel on 2017-06-23 due to here we consider action id from MultipleSelection not from SingleSelection table.
*/
--declare	 
	 @Mode INT = 1  ---------------  It is not use 
	,@LocationID INT  = 1   ---------------  It is not use 
	,@StartDate DATETIME = NULL ---- '2017-01-01'
	,@EndDate DATETIME = NULL   ----  '2017-12-01'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;


		------ Commented  by Sandip due to  it is not user 
		--IF @LocationID = 0 OR @LocationID IS NULL	
		--	BEGIN
		--		SET @LocationID = 1
		--	END  
		------End Comment
		
		IF OBJECT_ID('tempdb..#Veterans') IS NOT NULL
			BEGIN
				DROP TABLE #Veterans
			END

			Create Table #Veterans(
				CandidateID INT )
			Create Clustered Index IX_#Veterans_CandidateID on #Veterans(CandidateID desc)
			
			
			INSERT INTO #Veterans(CandidateID)
			select CandidateID from CandidatePortal 
				WITH(NOLOCK) WHERE PortalNameID=12 --viaquest candidate
			 
			 
	   
		;with tmp as (
		SELECT     
               count(CASE ms.ActionTaken
                      WHEN 1 
                      THEN ms.ActionTaken
                      END) AS 'Assessment',
               count(CASE ms.ActionTaken
                      WHEN 2 
                      THEN ms.ActionTaken
                      END) AS 'Prospective',
               count(CASE WHEN ms.ActionTaken=3 and SM.SubmissionStatus=2
                      THEN ms.ActionTaken
                      END) AS 'Submission',
			   count(CASE WHEN ms.ActionTaken=3 and SM.SubmissionStatus=1
                      THEN ms.ActionTaken
                      END) AS 'ReadyToSubmit',
               count(CASE ms.ActionTaken
                      WHEN 4 
                      THEN ms.ActionTaken
                      END) AS 'Shortlisted',
               count(CASE ms.ActionTaken
                      WHEN 5
                      THEN ms.ActionTaken
                      END) AS 'Interview',
               count(CASE ms.ActionTaken
                      WHEN 6
                      THEN ms.ActionTaken
                      END) AS 'OfferReceived',
               count(CASE ms.ActionTaken
                      WHEN 7
                      THEN ms.ActionTaken
                      END) AS 'OfferAccepted',
               count(CASE ms.ActionTaken
                      WHEN 8
                      THEN ms.ActionTaken
                      END) AS 'NotSubmitted',
               count(CASE ms.ActionTaken
                      WHEN 9
                      THEN ms.ActionTaken
                      END) AS 'Rejected',
               count(CASE ms.ActionTaken
                      WHEN 10
                      THEN ms.ActionTaken
                      END) AS 'Withdraw'
            from MultipleSelection MS WITH(NOLOCK)
				inner join SingleSelection SS WITH(NOLOCK)
					on Ms.SelectionID=SS.SelectionID
				inner join Selection S  WITH(NOLOCK)
					on S.SelectionID=sS.SelectionID
				inner join RequirementMaster RM  WITH(NOLOCK)
					on RM.RequirementID=S.RequirementID
				inner join ClientMaster CLM  WITH(NOLOCK)
					on CLM.ClientID=Rm.ClientID
				LEFT OUTER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
				LEFT OUTER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID 						
				INNER JOIN #Veterans vq on vq.CandidateID=s.CandidateID
				where CAST( MS.ActionTakenDate AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
						AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)	
			
			)

			
			select	isnull(tt.Assessment,0)as Assessment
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
					,EmailSent =(SELECT  count(0)
				FROM EmailToCandidate ETC WITH (NOLOCK)
				inner join EmailToCandidateTxn etxt WITH (NOLOCK) on etxt.EmailToCandidateID=etc.EmailToCandidateID
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=ETC.UserID
				INNER JOIN #Veterans vq on vq.CandidateID=etxt.CandidateID
				WHERE EmailSentTypeID = 2
					AND CAST( EmailSentDate AS DATE) 
						BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
							AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE))
					
					
				,EmailInbox =(SELECT  COUNT(0)
					FROM dbo.EmailReceiveFromSvcCandidate  etc WITH (NOLOCK)
						inner join dbo.EmailReceiveFromSvcMaster  ERM WITH (NOLOCK)
							on etc.EmailReceiveFromSvcID=erm.EmailReceiveFromSvcID
						INNER JOIN #Veterans vq on vq.CandidateID=etc.CandidateID
						WHERE  CAST( EmailReceiveDate AS DATE)  
							BETWEEN ISNULL(@StartDate, EmailReceiveDate)
								AND ISNULL(@EndDate, EmailReceiveDate))
				,Calls=(SELECT  COUNT(0)
				FROM dbo.CandidateCallConversationTxn  CCT WITH (NOLOCK)
				inner join UserMaster UM WITH (NOLOCK) on um.UserID=CCT.UserID
				
				INNER JOIN #Veterans vq on vq.CandidateID=cct.CandidateID
				WHERE  CAST( CandidateCallConversationDate AS DATE)  
					BETWEEN ISNULL(@StartDate, CandidateCallConversationDate)
						AND ISNULL(@EndDate, CandidateCallConversationDate))
						
						
				,Hired=(SELECT  COUNT(0)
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
						INNER JOIN #Veterans vq on vq.CandidateID=s.CandidateID
					WHERE SS.ActionID = 7
						AND Ms.actionTaken = 7
						AND OAM.HiringStatusID = 2
						AND CAST(isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) as  DATE) 
							BETWEEN  CAST(ISNULL(@StartDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE)
								AND CAST(ISNULL(@EndDate, isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate)) AS DATE))
					
				FROM tmp tt	
		 
		
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO



CREATE PROCEDURE [Usp_Service_DailySubmissionReport_Veterans]
/*
Author		:	Haresh 
Created ON.	:	04/07/2017
Description :	Summery Report of Daily Submission,shortlisted ,interview and offer accepted of veterans profile ............
Parameter	:	EXec [Usp_Service_DailySubmissionReport_Veterans] 
*/
AS
BEGIN
	BEGIN TRY
		
		SET NOCOUNT ON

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
			 
				SELECT Client.ClientName AS 'Client Name'
					,RM.RequirementCode AS 'Job Code'
					,JTM.JobTitleText AS 'Job Title'
					,CM.FirstName + ' ' + isnull(CM.LastName, '') AS 'Candidate'
					--,um.DisplayUserName AS 'By'
					,'By' = (SELECT TOP 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
								INNER JOIN UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
								WHERE Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3) 

					,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'
					,AM.ActionName 'Currently On'
					,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'
					,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'
					,Client.ClientAccountTypeID
				FROM Selection S WITH(NOLOCK)
				inner join #Veterans vets on vets.CandidateID=s.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCTxn WITH(NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = Ms.UserID
				INNER JOIN OfferAcceptedTXN oaTxn WITH(NOLOCK) ON oaTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = oaTxn.OfferAcceptedID
				WHERE SS.ActionID = 7
					AND Ms.ActionTaken = 7
					AND OAM.HiringStatusID in (1,2)
					AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0   

				SELECT Client.ClientName AS 'Client Name'
					,RM.RequirementCode AS 'Job Code'
					,JTM.JobTitleText AS 'Job Title'
					,CM.FirstName + ' ' + isnull(CM.LastName, '') AS 'Candidate'
					--,um.DisplayUserName AS 'By'
					,'By' = (Select top 1 um.DisplayUserName from MultipleSelection	mss  WITH (NOLOCK)
						inner join UserMaster UM  WITH (NOLOCK) on  mss.UserID=um.UserID  
							where Mss.SelectionID= S.SelectionID and mss.ActionTaken = 3) 
					,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'
					,AM.ActionName 'Currently On'
					,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'
					,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'
					,IRM.InterviewResultText AS 'Status'
					,Client.ClientAccountTypeID
				FROM Selection S  WITH(NOLOCK)
				inner join #Veterans vets on vets.CandidateID=s.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCTxn WITH(NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = Ms.UserID
				INNER JOIN InterviewTXN iTxn WITH(NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN InterviewMaster IM WITH(NOLOCK) ON IM.InterviewID = iTxn.InterviewID
				INNER JOIN InterviewResultMaster IRM WITH(NOLOCK) ON IM.InterviewResultID = IRM.InterviewResultID
				WHERE SS.ActionID = 5
					AND Ms.ActionTaken = 5
					AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0   	

				SELECT Client.ClientName AS 'Client Name'
					,RM.RequirementCode AS 'Job Code'
					,JTM.JobTitleText AS 'Job Title'
					,CM.FirstName + ' ' + isnull(CM.LastName, '') AS 'Candidate'
					,um.DisplayUserName AS 'By'
					,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'
					,AM.ActionName AS 'Currently On'
					,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'
					,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'
					,Client.ClientAccountTypeID
				FROM Selection S WITH(NOLOCK)
				inner join #Veterans vets on vets.CandidateID=s.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCTxn WITH(NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = Ms.UserID
				
				WHERE SS.ActionID >= 4
					AND Ms.ActionTaken = 4
					AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0   



				SELECT Client.ClientName AS 'Client Name'
					,RM.RequirementCode AS 'Job Code'
					,JTM.JobTitleText AS 'Job Title'
					,CM.FirstName + ' ' + isnull(CM.LastName, '') AS 'Candidate'
					,um.DisplayUserName AS 'By'
					,convert(VARCHAR(15), S.SelectionDate, 101) AS 'Date'
					,CASE 
						WHEN sm.SubmissionStatus = 1
							THEN 'Ready to Submit'
						ELSE 'Submitted'
						END AS 'Currently On'
					,isnull(CCTxn.ClientContactName, '') AS 'VM Manager'
					,isnull(CCTxn.ContactNumber, '') AS 'VM Contact'
					,Client.ClientAccountTypeID
				FROM Selection S WITH(NOLOCK)
				inner join #Veterans vets on vets.CandidateID=s.CandidateID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN ClientMaster Client WITH(NOLOCK) ON Client.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
				LEFT OUTER JOIN RequirementVMSManager RVM WITH(NOLOCK) ON RVM.RequirementID = RM.RequirementID
				LEFT OUTER JOIN ClientContactTxn CCTxn WITH(NOLOCK) ON CCTxn.ClientContactTxnID = RVM.ClientContactTxnID
				INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK) ON AM.ActionID = SS.ActionID
				INNER JOIN MultipleSelection Ms WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID
				INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = Ms.UserID
				INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID = Ms.MultipleSelectionID
				INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID
				WHERE SS.ActionID >= 3 and sm.SubmissionStatus=2
					AND Ms.ActionTaken = 3
					AND DATEDIFF(day, Ms.ActionTakenDate, GETDATE()) = 0   	
		--	END
		--END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO



CREATE PROCEDURE [USP_Service_OpenRequirementNotificationDaily]
	-- ============================================================ -- 
	--	CREATED BY		:	SHAILESH DESAI
	--	Description		:	Fetch the daily Open Requirement Notification.
	--  Parameters		:   Exec USP_Service_OpenRequirementNotificationDaily 
	-- ============================================================ -- 
	/* 
	---------------------------------------------------------
	Changed History
	SrNo		Updated date		Updated By				DESC
	1			09-AUG-2023			Shailesh Desai			Added New Column CAB ID 9799
	1			10-Jan-2024			Shailesh Desai			Added New Column CAB ID 10140	
	*/
AS
BEGIN
	SET NOCOUNT ON;
	

IF OBJECT_ID('tempdb..#TRequirementIDs') IS NOT NULL
			BEGIN
				DROP TABLE #TRequirementIDs
			END

Create Table #TRequirementIDs(
				RequirementID INT )

				INSERT INTO #TRequirementIDs(RequirementID)

				SELECT RM.RequirementID from RequirementMaster RM 
				INNER JOIN RequirementStatusTxn RST ON RST.RequirementID = RM.RequirementID				
				WHERE CAST(CreatedDate AS DATETIME) >= DATEADD(DAY, -1, GETDATE()) 
				 AND RST.StatusID = 1
				AND RM.ClientID<>110
;With CTE
AS
(
SELECT RM.RequirementID,RM.RequirementCode,
	   Submission = (SELECT COUNT(0) 
					 FROM MultipleSelection AS MS WITH (NOLOCK)
						INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
						INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
						INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID					
						INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
					WHERE MS.ActionTaken = 3
							AND SM.SubmissionStatus = 2
							AND SS.ActionID >= 3												
							AND CAST(MS.ActionTakenDate AS DATETIME) >= DATEADD(DAY, -1, GETDATE())
							AND  S.RequirementID = TM.RequirementID												
									),
		CallCount = (SELECT Count(0)
						FROM CandidateCallConversationTxn WITH(NOLOCK)
						WHERE RequirementID = TM.RequirementID
						),
		RM.CreatedDate,
		SM.StatusName,
		AccountManager = ISNULL(UAM.DisplayUserName,'--'),
		ServiceDeliveryManager= ISNULL(USDM.DisplayUserName,'--'),
		RecruiterName = ISNULL(URC.DisplayUserName,'--'),
		JTM.JobTitleText
FROM #TRequirementIDs TM
INNER JOIN RequirementMaster RM WITH(NOLOCK) ON tm.RequirementID = RM.RequirementID
LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) ON rmTxn.RequirementID = RM.RequirementID
LEFT OUTER JOIN UserMaster UAM WITH (NOLOCK) ON UAM.UserID = rmTxn.AccountManager
LEFT OUTER JOIN UserMaster USDM WITH (NOLOCK) ON USDM.UserID = rmTxn.SDMID
LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
LEFT OUTER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
LEFT OUTER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
LEFT OUTER JOIN UserMaster URC WITH (NOLOCK) ON URC.UserID = RAT.UserID
LEFT JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
 )

SELECT CTE.RequirementID
		,CTE.RequirementCode
		,CTE.Submission
		,CTE.CallCount
		,CreatedDate
		,StatusName
		,AccountManager
		,ServiceDeliveryManager
		,RecruiterName
		,JobTitleText
FROM CTE 
WHERE CTE.Submission = 0 and CallCount = 0

	SET NOCOUNT OFF;
END

GO


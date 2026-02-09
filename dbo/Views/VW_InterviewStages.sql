

CREATE VIEW [dbo].[VW_InterviewStages]
AS
SELECT RM.ClientID, S.RequirementID, S.CandidateId, s.SelectionID, Ms.MultipleSelectionID,
	 CAST(IDtl.InterviewDateTime as DATE) as ActionTakenDate, 5 ActionTaken, InterviewResultID,
	 Assesment.UserID as AssesmentByUserID, MS.UserID as ActionTakenByUserID, Sub.UserId as SubmissionByUserID
	 FROM MultipleSelection MS WITH (NOLOCK)
					INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
					INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
					INNER JOIN Selection s WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
					INNER JOIN ( SELECT ID.InterviewDetailID,
						 ID.InterviewID,
						 ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID DESC) srno,
						 InterviewDateTime
					FROM InterviewDetail ID WITH (NOLOCK)
					) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
					INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=s.RequirementID
					INNER JOIN MultipleSelection Assesment WITH(NOLOCK) ON S.SelectionID=Assesment.SelectionID and Assesment.ActionTaken = 1
					INNER JOIN MultipleSelection Sub WITH(NOLOCK) ON S.SelectionID=Sub.SelectionID and Sub.ActionTaken = 3
				WHERE Ms.CompanyID = 1
					AND (MS.ActionTaken NOT IN (8,9,10))
					AND Ms.ActionTaken = 5	
					AND RM.ClientID <> 110

GO


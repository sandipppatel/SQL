

CREATE VIEW [dbo].[VW_RequirementRejectionSummary]
AS

Select X.RequirementID, SFSM.ReasonForDeclinationText ReasonText,   '1 Declined' AS StatusName , ClientName, JobTitleText, ModifiedStatusDate as ActionDate,
	NULL as ClientFeedback,
	NULL as CandidateFeedback
    from ReasonForDeclinationMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, RDM.ReasonForDeclinationID --as ReasonText, ISNULL(SM.StatusName, 'Declined') StatusName 
    ,clm.ClientName, JTM.JobTitleText, RST.ModifiedStatusDate
    from ReasonForDeclinationMaster RDM WITH(NOLOCK)
    LEFT JOIN  RequirementMaster RM WITH(NOLOCK) ON RM.ReasonForDeclinationID = RDM.ReasonForDeclinationID
    LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID = RST.RequirementID
    LEFT JOIN StatusMaster SM WITH(NOLOCK) ON RST.StatusID = SM.StatusID
    LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
and RST.StatusID = 8
    Where RST.ModifiedStatusDate >=  '2019-01-01 00:00:00.000' 
)X On X.ReasonForDeclinationID= SFSM.ReasonForDeclinationID

UNION ALL

Select X.RequirementID, SFSM.IntensityDescription ReasonText,   '2 Submission Rejection' AS StatusName , ClientName, JobTitleText, ActionTakenDate as ActionDate,
	NULL as ClientFeedback,
	NULL as CandidateFeedback
    from IntensityMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, IDS.IntensityMasterID --as ReasonText, ISNULL(SM.StatusName, 'Declined') StatusName 
    ,clm.ClientName, JTM.JobTitleText, Ms.ActionTakenDate
    from IntensityDetailSelection IDS WITH(NOLOCK)
    LEFT JOIN Selection S WITH(NOLOCK) ON IDS.SelectionID = S.SelectionID
    LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = s.SelectionID
    LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
    LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
and MS.ActionTaken = 3 
    Where Ms.ActionTakenDate >=  '2019-01-01 00:00:00.000' AND IDS.ResumeStatus in (0,3)
)X On X.IntensityMasterID= SFSM.IntensityMasterID

UNION ALL 

Select X.RequirementID, 
	SFSM.IntensityDescription ReasonText,   
	'3 Rejection on Interview' AS StatusName , 
	ClientName, 
	JobTitleText, 
	ActionTakenDate as ActionDate,
	ClientFeedback,
	CandidateFeedback
    from IntensityMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, IDS.IntensityMasterID --as ReasonText, ISNULL(SM.StatusName, 'Declined') StatusName 
    ,clm.ClientName, JTM.JobTitleText, Ms.ActionTakenDate, ClientFeedbackDescription as ClientFeedback ,CandidateFeedbackDescription as CandidateFeedback
    from InterviewDetail ID WITH(NOLOCK) 
		INNER JOIN InterviewMaster IM WITH(NOLOCK) ON ID.InterviewID = IM.InterviewID
		INNER JOIN InterviewTxn IT WITH(NOLOCK) ON IT.InterviewID = IM.InterviewID
	    INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = IT.MultipleSelectionID
	    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
		LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
		LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
		INNER JOIN IntensityDetailSelection IDS WITH(NOLOCK) ON IDS.SelectionID = S.SelectionID
	Where IM.InterviewResultID = 4
		AND MS.Actiontaken = 5
		AND Ms.ActionTakenDate >=  '2019-01-01 00:00:00.000'  
)X On X.IntensityMasterID= SFSM.IntensityMasterID


UNION ALL
    
Select X.RequirementID, SFSM.ReasonText,  '5 Not Submitted' AS StatusName, ClientName , JobTitleText, ActionTakenDate as ActionDate,
	NULL as ClientFeedback,
	NULL as CandidateFeedback
    from ReasonForStagesMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, RJM.ReasonID
    --SFSM.ReasonText, MS.MultipleSelectionID --, ISNULL(AM.ActionName, 'Rejected') StatusName
    ,clm.ClientName, JTM.JobTitleText, MS.ActionTakenDate
     from  ReasonForStagesMaster SFSM WITH(NOLOCK)
     LEFT JOIN NotSubmittedMaster RJM WITH(NOLOCK)   ON RJM.ReasonID = SFSM.ReasonID
    LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = RJM.MultipleSelectionID
    LEFT JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
    LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID =RM.RequirementID
    LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
Where Ms.ActionTaken = 8
--AND RM.RequirementCode = 'RCI-VBC-25458'
AND MS.ActionTakenDate >= '2019-01-01 00:00:00.000' 
)X On X.ReasonID= SFSM.ReasonID

UNION ALL

Select X.RequirementID, SFSM.ReasonText,  '6 Withdraw' AS StatusName, ClientName , JobTitleText, ActionTakenDate as ActionDate,
	NULL as ClientFeedback,
	NULL as CandidateFeedback
    from ReasonForStagesMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, RJM.ReasonID
    --SFSM.ReasonText, MS.MultipleSelectionID --, ISNULL(AM.ActionName, 'Rejected') StatusName
    ,clm.ClientName, JTM.JobTitleText, MS.ActionTakenDate
     from  ReasonForStagesMaster SFSM WITH(NOLOCK)
     LEFT JOIN 
    WithdrawMaster RJM WITH(NOLOCK)   ON RJM.ReasonID = SFSM.ReasonID
    LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = RJM.MultipleSelectionID
    LEFT JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
    LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID =RM.RequirementID
    LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
Where Ms.ActionTaken = 10
--AND RM.RequirementCode = 'RCI-VBC-25458'
AND MS.ActionTakenDate >= '2019-01-01 00:00:00.000' 
)X On X.ReasonID= SFSM.ReasonID

UNION ALL

Select X.RequirementID, SFSM.ReasonText,  '4 Rejected' AS StatusName, ClientName , JobTitleText, ActionTakenDate as ActionDate,
	NULL as ClientFeedback,
	NULL as CandidateFeedback
    from ReasonForStagesMaster SFSM WITH(NOLOCK)
LEFT JOIN 
(
Select RM.RequirementCode RequirementID, RJM.ReasonID
    --SFSM.ReasonText, MS.MultipleSelectionID --, ISNULL(AM.ActionName, 'Rejected') StatusName
    ,clm.ClientName, JTM.JobTitleText, MS.ActionTakenDate
     from  ReasonForStagesMaster SFSM WITH(NOLOCK)
     LEFT JOIN 
    RejectedMaster RJM WITH(NOLOCK)   ON RJM.ReasonID = SFSM.ReasonID
    LEFT JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = RJM.MultipleSelectionID
    LEFT JOIN Selection S WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
    LEFT JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID =RM.RequirementID
    LEFT JOIN ClientMaster CLM WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
    LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobTitleID = JTM.JobTitleID
Where Ms.ActionTaken = 9
--AND RM.RequirementCode = 'RCI-VBC-25458'
AND MS.ActionTakenDate >= '2019-01-01 00:00:00.000' 
)X On X.ReasonID= SFSM.ReasonID

GO


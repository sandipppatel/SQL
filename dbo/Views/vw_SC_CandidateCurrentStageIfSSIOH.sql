CREATE VIEW [dbo].[vw_SC_CandidateCurrentStageIfSSIOH]
AS
     SELECT DISTINCT
            S1.CandidateID
     FROM Selection S1 WITH (NOLOCK)
          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S1.SelectionID
          INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
          INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S1.CandidateID
		LEFT JOIN CandidateFlag CF WITH(NOLOCK) ON CM.CandidateID = CF.CandidateID
          LEFT JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
          LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
          LEFT JOIN ShortlistedMaster SLM WITH (NOLOCK) ON SLM.MultipleSelectionID = MS.MultipleSelectionID
          LEFT JOIN InterviewTxn IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
          LEFT JOIN InterviewDetail ID WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
          LEFT JOIN OfferReceivedTXN ORT WITH (NOLOCK) ON ORT.MultipleSelectionID = MS.MultipleSelectionID
          LEFT JOIN OfferReceivedMaster ORM WITH (NOLOCK) ON ORM.OfferReceivedID = ORT.OfferReceivedID
          LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
          LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
          LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
          LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
          LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID				  -- project status (1,direct, convt to perm,)
     WHERE (((SS.ActionID = 7
            AND HSM.HiringStatusID IS NOT NULL
            AND (HSM.HiringStatusID IN(1, 2)))
          AND EPSD.EmploymentProjectStatusMasterID IN(1, 9, 11))
     OR (SS.ActionID = 4
         AND SLM.ShortlistedStatus NOT IN(1, 3))
OR (SS.ActionID = 5
    AND ID.InterviewResultID NOT IN(2, 4, 5))
OR (SS.ActionID = 6
    AND ORM.IsOfferReceived NOT IN(0))
OR (SS.ActionID = 3
AND SM.SubmissionStatus = 2)) OR CF.FlagID IN (8,9);

GO


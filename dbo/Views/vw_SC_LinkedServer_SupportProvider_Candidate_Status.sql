CREATE VIEW [dbo].[vw_SC_LinkedServer_SupportProvider_Candidate_Status]  
/*  
-- ==========================================================================  
-- Author:        Haresh Kyada  
-- Create date:   12-Aug-2023  
-- Description:   Get the list of candidate on current Status on applied job  
-- Updated:       16-Jul-2025 - Added LinkID column from CandidateMaster  
-- ==========================================================================  
*/  
AS  
SELECT   
    ROW_NUMBER() OVER (PARTITION BY S.SelectionID ORDER BY S.CandidateID ASC) AS RowNum,  
    S.CandidateID,  
    S.SelectionID,  
    S.RequirementID,  
    CM.LinkID, -- ✅ LinkID added  
    AppliedBy = ISNULL(Applied.AppliedBy, 3),  
    Submit.SubmissionID,  
    Short.ShortlistedID,  
    interview.InterviewID,  
    interview.InterviewResultID,  
    WithdrawID,  
    MNotSelect.NotSubmittedID,  
    OfferSent.OfferReceivedID,  
    Offer.OfferAcceptedID,  
    StatusFilter = CASE   
        WHEN Submit.SubmissionID IS NOT NULL THEN 4  
        WHEN Short.ShortlistedID IS NOT NULL THEN 5  
        WHEN interview.InterviewID IS NOT NULL AND interview.InterviewResultID = 1 THEN 6  
        WHEN interview.InterviewID IS NOT NULL AND interview.InterviewResultID = 3 THEN 7  
        WHEN OfferSent.OfferReceivedID IS NOT NULL THEN 8  
        WHEN Offer.OfferAcceptedID IS NOT NULL THEN 9  
        WHEN MNotSelect.NotSubmittedID IS NOT NULL THEN 10  
        WHEN WithdrawID IS NOT NULL THEN 11  
        WHEN Applied.AppliedBy IS NOT NULL THEN Applied.AppliedBy  
        ELSE 3  
    END 
	,CM.CompanyID
FROM SingleSelection SS WITH (NOLOCK)  
INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID  
INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID -- ✅ JOIN for LinkID  
LEFT JOIN MultipleSelection Assement WITH (NOLOCK)  
    ON Assement.SelectionID = SS.SelectionID AND Assement.ActionTaken = 2  
LEFT JOIN (  
    SELECT   
        SS.SelectionID,  
        MS.CompanyID AS AppliedByCompnayID,  
        AppliedBy = CASE   
            WHEN OnlineApplied.AppliedByCandidate IS NOT NULL THEN 1  
            WHEN MS.CompanyID = AssessmentUser.CompanyID AND AssessmentUser.CompanyID = 14 THEN 3  
            WHEN MS.CompanyID = AssessmentUser.CompanyID AND AssessmentUser.CompanyID = 1 THEN 3  
            WHEN MS.CompanyID = AssessmentUser.CompanyID AND AssessmentUser.CompanyID NOT IN (1, 14) THEN 2  
            ELSE 3  
        END  
    FROM Selection SS WITH (NOLOCK)  
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID AND MS.ActionTaken = 2  
    LEFT JOIN UserMaster AssessmentUser WITH (NOLOCK) ON AssessmentUser.UserID = MS.UserID  
    LEFT JOIN (  
        SELECT   
            1 AS AppliedByCandidate,  
            SS1.SelectionID,  
            MS1.UserID,  
            MS1.MultipleSelectionID,  
            SS1.ActionID  
        FROM CandidateSelfApplied CSA WITH (NOLOCK)  
        INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON MS1.MultipleSelectionID = CSA.MultipleSelectionID  
        INNER JOIN SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = MS1.SelectionID  
        WHERE SS1.ActionID IN (1, 2)  
    ) AS OnlineApplied ON OnlineApplied.SelectionID = SS.SelectionID  
    WHERE MS.ActionTaken = 2  
) Applied ON Applied.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        sTxn.SubmissionID,  
        S.SelectionID  
    FROM SubmissionMaster Submit WITH (NOLOCK)  
    INNER JOIN SubmissionTxn sTxn WITH (NOLOCK) ON sTxn.SubmissionID = Submit.SubmissionID  
    INNER JOIN MultipleSelection MSub WITH (NOLOCK) ON MSub.MultipleSelectionID = sTxn.MultipleSelectionID AND MSub.ActionTaken = 3  
    INNER JOIN SingleSelection S WITH (NOLOCK) ON S.SelectionID = MSub.SelectionID AND S.ActionID = 3  
) Submit ON Submit.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        SS.SelectionID,  
        ShortM.ShortlistedID  
    FROM SingleSelection SS WITH (NOLOCK)  
    INNER JOIN MultipleSelection MShort WITH (NOLOCK) ON MShort.SelectionID = SS.SelectionID AND MShort.ActionTaken = 4  
    LEFT JOIN ShortlistedMaster ShortM WITH (NOLOCK) ON ShortM.MultipleSelectionID = MShort.MultipleSelectionID  
    WHERE SS.ActionID = 4  
) Short ON Short.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        iTxn.InterviewID,  
        MInv.SelectionID,  
        IM.InterviewResultID  
    FROM MultipleSelection MInv WITH (NOLOCK)  
    INNER JOIN SingleSelection S WITH (NOLOCK) ON S.SelectionID = MInv.SelectionID AND S.ActionID = 5  
    INNER JOIN InterviewTxn iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = MInv.MultipleSelectionID  
    INNER JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = iTxn.InterviewID  
    LEFT JOIN (  
        SELECT   
            ROW_NUMBER() OVER (PARTITION BY InterviewID ORDER BY InterviewDetailID DESC) AS RowNum,  
            InterviewID,  
            InterviewResultID,  
            InterviewDetailID  
        FROM InterviewDetail  
    ) InterviewDetails ON InterviewDetails.RowNum = 1 AND InterviewDetails.InterviewID = IM.InterviewID  
    LEFT JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID = InterviewDetails.InterviewResultID  
    WHERE MInv.ActionTaken = 5  
) interview ON interview.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        SS.SelectionID,  
        WM.WithdrawID  
    FROM SingleSelection SS WITH (NOLOCK)  
    INNER JOIN MultipleSelection WMS WITH (NOLOCK) ON WMS.SelectionID = SS.SelectionID AND WMS.ActionTaken = 10  
    INNER JOIN WithdrawMaster WM WITH (NOLOCK) ON WM.MultipleSelectionID = WMS.MultipleSelectionID  
    WHERE SS.ActionID = 10  
) Withdraw ON Withdraw.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        ROW_NUMBER() OVER (PARTITION BY SelectionID ORDER BY MultipleSelectionID ASC) AS RowNum,  
        NotSubmittedID,  
        SelectionID,  
        MultipleSelectionID  
    FROM (  
        SELECT   
            NotSubmittedID,  
            NMS.SelectionID,  
            NMS.MultipleSelectionID  
        FROM NotSubmittedMaster NSM WITH (NOLOCK)  
        INNER JOIN MultipleSelection NMS WITH (NOLOCK) ON NMS.MultipleSelectionID = NSM.MultipleSelectionID  
        INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = NMS.SelectionID  
        WHERE SS.ActionID = 8  
        UNION  
        SELECT   
            RejectedID,  
            MS.SelectionID,  
            MS.MultipleSelectionID  
        FROM RejectedMaster RJM WITH (NOLOCK)  
        INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = RJM.MultipleSelectionID  
        INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID  
        WHERE SS.ActionID = 9  
    ) NegativeStage  
) MNotSelect ON MNotSelect.SelectionID = S.SelectionID AND MNotSelect.RowNum = 1  
LEFT JOIN (  
    SELECT   
        ORM.OfferReceivedID,  
        MOR.SelectionID  
    FROM OfferReceivedMaster ORM WITH (NOLOCK)  
    INNER JOIN OfferReceivedTxn ORTxn WITH (NOLOCK) ON ORTxn.OfferReceivedID = ORM.OfferReceivedID  
    INNER JOIN MultipleSelection MOR WITH (NOLOCK) ON MOR.MultipleSelectionID = ORTxn.MultipleSelectionID AND MOR.ActionTaken = 6  
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MOR.SelectionID  
    WHERE SS.ActionID = 6  
) OfferSent ON OfferSent.SelectionID = S.SelectionID  
LEFT JOIN (  
    SELECT   
        OAM.OfferAcceptedID,  
        SS.SelectionID  
    FROM OfferAcceptedMaster OAM WITH (NOLOCK)  
    INNER JOIN OfferAcceptedTXN OATxn WITH (NOLOCK) ON OAM.OfferAcceptedID = OATxn.OfferAcceptedID  
    INNER JOIN MultipleSelection MOffer WITH (NOLOCK) ON OATxn.MultipleSelectionID = MOffer.MultipleSelectionID  
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MOffer.SelectionID  
    WHERE SS.ActionID = 7  
) Offer ON Offer.SelectionID = S.SelectionID  
WHERE CM.LinkID IS NOT NULL

GO


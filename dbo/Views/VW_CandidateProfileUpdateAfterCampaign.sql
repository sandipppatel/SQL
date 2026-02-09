

CREATE VIEW [dbo].[VW_CandidateProfileUpdateAfterCampaign]
AS 
WITH ESendCan AS(
SELECT ETC.EmailToCandidateID,
       ETXN.CandidateID,
       ETC.EmailSentDate,
       ETC.UserID
FROM EmailToCandidate etc WITH (NOLOCK)
     INNER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
WHERE ETC.EmailSentTypeID = 13
UNION
SELECT ETC.EmailToCandidateID,
       ETXN.CandidateID,
       ETC.EmailSentDate,
       ETC.UserID
FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK)
     INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
WHERE ETC.EmailSentTypeID = 13
)
Select Cm.*, 
	Cand.ProfileUpdateDateByCandidate, 
	Cand.ProfileUpdatedOn, 
	CASE WHEN CM.EmailSentDate < ISNULL(Cand.ProfileUpdateDateByCandidate,Cand.ProfileUpdatedOn) THEN 1 ELSE 0 END IsProfileUpdated,
	UM.DisplayUserName
 FROM ESendCan cm WITH (NOLOCK)
 Inner join CandidateMaster Cand WITH(NOLOCK) ON CM.CandidateID = Cand.CandidateID 
 Inner join UserMaster UM WITH(NOLOCK) ON UM.UserID = CM.UserID
;

GO


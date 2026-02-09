CREATE view [VW_CandidatesInactiveMartix] as
SELECT
    CM.CandidateID,
    CM.FirstName,
    CM.LastName,
    CM.ClientID,
    CM.CompanyID,
    CM.Email,
    CM.Mobile,
    CM.Birthdate,
    CM.Over18Age,
    CPC.IsEmail,
    CPC.IsPhone,
    CPC.IsSMS,
    CM.ModifiedDate,
    CM.ProfileUpdatedOn,
    CM.CreatedDate,
    CLT.LoginTimeStamp AS LastLoginTime,
    CR.CreatedDate AS ResumeUpdatedTime,
    FORMAT(
       
        GREATEST (
            CLT.LoginTimeStamp,
            CM.ModifiedDate,
            CR.CreatedDate,
            CM.ProfileUpdatedOn,
            CM.CreatedDate
        ),'yyyy-MM-dd'
    ) as lastActiveDate
FROM
    CandidateMaster CM WIth (NOLOCK)
    LEFT JOIN (
        SELECT
            CandidateID,
            MAX(LoginTimeStamp) AS LoginTimeStamp
        FROM
            CandidateLoginTxn WIth (NOLOCK)
        WHERE
            CandidateID > 0
        GROUP BY
            CandidateID
    ) AS CLT ON CLT.CandidateID = CM.CandidateID
    LEFT JOIN CandidateResume CR WIth (NOLOCK) ON CR.CandidateID = CM.CandidateID
    LEFT JOIN CandidatePreferredCommunication CPC WIth (NOLOCK) ON CPC.CandidateID = CM.CandidateID
where
    CM.VerifiedByEmail = 1

GO


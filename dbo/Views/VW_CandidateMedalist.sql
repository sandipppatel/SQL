
CREATE view [dbo].[VW_CandidateMedalist] as
WITH
    ActionHistory AS (
        SELECT
            S.CandidateID,
            MAX(A.ActionID) AS MaxActionID
        FROM
            Selection S WITH (NOLOCK)
            INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
            INNER JOIN ActionMaster A WITH (NOLOCK) ON A.ActionID = MS.ActionTaken
        GROUP BY
            S.CandidateID
    ),
    CandidateMedalist AS (
        SELECT
            CM.CandidateID,
            CM.FirstName,
            CM.LastName,
            CM.Email,
            CM.Mobile,
			CM.ClientID,
			CM.CompanyID,
			FORMAT(CM.Birthdate,'MM-dd') as Birthdate,
            CM.Over18Age,
			FORMAT(CM.ModifiedDate,'yyyy-MM-dd') as ModifiedDate,
            AH.MaxActionID,
            CM.VerifiedByEmail,
            CPC.IsEmail,
            CPC.IsPhone,
            CPC.IsSMS,
            CDT.DisabilityID,
            CASE
                WHEN AH.MaxActionID = 7 THEN 'GM'
                WHEN AH.MaxActionID IN (3, 4, 5, 6) THEN 'SM'
                WHEN AH.MaxActionID IN (1, 2) THEN 'BM'
                ELSE 'NE'
            END AS MedalCategory
        FROM
            CandidateMaster CM WITH (NOLOCK)
            LEFT JOIN ActionHistory AH WITH (NOLOCK) ON AH.CandidateID = CM.CandidateID
            LEFT JOIN CandidatePreferredCommunication CPC WITH (NOLOCK) ON CPC.CandidateID = CM.CandidateID
            LEFT JOIN CandidateDisabilityTxn CDT  WITH (NOLOCK)ON CDT.CandidateID = CM.CandidateID
    )
SELECT DISTINCT 
    CandidateID,
	ClientID,
	CompanyID,
    FirstName,
    LastName,
    Email,
    Mobile,
    Birthdate,
    Over18Age,
    MaxActionID,
    MedalCategory,
	ModifiedDate,
    VerifiedByEmail,
    IsEmail,
    IsPhone,
    IsSMS,
    DisabilityID
FROM
    CandidateMedalist
	where MaxActionID>0

GO


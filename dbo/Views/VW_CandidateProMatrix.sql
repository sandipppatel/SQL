
Create view [dbo].[VW_CandidateProMatrix] as
WITH
    ActionHistory AS (
        SELECT
            S.CandidateID,
            MAX(A.ActionID) AS MaxActionID
        FROM
            Selection S
            INNER JOIN MultipleSelection MS ON S.SelectionID = MS.SelectionID
            INNER JOIN ActionMaster A ON A.ActionID = MS.ActionTaken
        GROUP BY
            S.CandidateID
    ),
    CandidateProfile AS (
        SELECT
            CM.CandidateID,
            CM.FirstName,
            CM.LastName,
            CM.Email,
            CM.Mobile,
            CM.Birthdate,
            CM.Over18Age,
			CM.ClientID,
			CM.CompanyID,
            FORMAT(CM.ModifiedDate, 'yyyy-MM-dd') AS ModifiedDate,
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
            CandidateMaster CM
            LEFT JOIN ActionHistory AH ON AH.CandidateID = CM.CandidateID
            LEFT JOIN CandidatePreferredCommunication CPC ON CPC.CandidateID = CM.CandidateID
            LEFT JOIN CandidateDisabilityTxn CDT ON CDT.CandidateID = CM.CandidateID
    ),
    ExperienceData AS (
        SELECT 
            CR.CandidateID,
            ED.TotalYears,
            CASE 
                WHEN ED.TotalYears <= 1 THEN 'Fresher/Entry Level'
                WHEN ED.TotalYears > 1 AND ED.TotalYears <= 3 THEN '1–3 Years'
                WHEN ED.TotalYears > 3 AND ED.TotalYears <= 5 THEN '3–5 Years'
                WHEN ED.TotalYears > 5 AND ED.TotalYears <= 10 THEN '5–10 Years'
                WHEN ED.TotalYears > 10 AND ED.TotalYears <=15 THEN  '10–15 Years'
				WHEN ED.TotalYears > 15 THEN  '15+ Years'
            END AS ExperienceCategory,
            CA.CityName,
            CA.StateName
        FROM 
            ExperienceDetail ED WITH (NOLOCK)
            INNER JOIN ResumeExperiences RS WITH (NOLOCK) ON RS.ExperiencesID = ED.ExperiencesID
            INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
            INNER JOIN View_Candidate_Address CA WITH (NOLOCK) ON CA.CandidateID = CR.CandidateID
        WHERE 
             ED.TotalYears IS NOT NULL
    )
SELECT
    CM.CandidateID,
	CM.ClientID,
	CM.CompanyID,
    CM.FirstName,
    CM.LastName,
    CM.Email,
    CM.Mobile,
    CM.Birthdate,
    CM.Over18Age,
    CM.MaxActionID,
    CM.MedalCategory,
    CM.ModifiedDate,
    CM.VerifiedByEmail,
    CM.IsEmail,
    CM.IsPhone,
    CM.IsSMS,
    CM.DisabilityID,
    EX.TotalYears,
    EX.ExperienceCategory,
    EX.CityName,
    EX.StateName
FROM
    CandidateProfile CM
    LEFT JOIN ExperienceData EX ON CM.CandidateID = EX.CandidateID
WHERE
    CM.MaxActionID > 0;

GO


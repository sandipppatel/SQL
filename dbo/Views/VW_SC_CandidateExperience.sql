CREATE VIEW [dbo].[VW_SC_CandidateExperience]
---- =============================================
---- Author		: Aravindhan
---- Create date	: 14-Mar-2022
---- Description	: Get all Candidate Experience
---- =============================================
AS
WITH RankedExperiences AS (
    SELECT 
        CR.CandidateID, 
        ED.TotalYears, 
        ED.ExperiencesID,
        CASE 
            WHEN ED.TotalYears <= 1 THEN 'Fresher/Entry Level'
            WHEN ED.TotalYears > 1 AND ED.TotalYears <= 3 THEN '1 – 3 Years'
            WHEN ED.TotalYears > 3 AND ED.TotalYears <= 5 THEN '4 – 5 Years'
            WHEN ED.TotalYears > 5 AND ED.TotalYears <= 10 THEN '6 – 10 Years' 
            WHEN ED.TotalYears > 10 THEN '10 + Years' 
        END AS Experience, 
        CA.CityName, 
        CA.StateName,
        ROW_NUMBER() OVER (PARTITION BY CR.CandidateID ORDER BY ED.TotalYears DESC) AS RowNum,
		JM.JobTitleText
    FROM ExperienceDetail ED WITH (NOLOCK)
    INNER JOIN ResumeExperiences RS WITH (NOLOCK) 
        ON RS.ExperiencesID = ED.ExperiencesID
    INNER JOIN CandidateResume CR WITH (NOLOCK) 
        ON CR.ResumeID = RS.ResumeID
    LEFT OUTER JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID  
    LEFT OUTER JOIN JobTitleMaster JM  WITH (NOLOCK) ON JM.JobTitleID = EJT.JobTitleID
    INNER JOIN [dbo].[View_Candidate_Address] CA WITH (NOLOCK) 
        ON CA.CandidateID = CR.CandidateID
    WHERE ED.TotalYears IS NOT NULL
    AND NOT EXISTS (
        SELECT 1 
        FROM CandidateFlag CF WITH (NOLOCK)
        WHERE CF.FlagID IN (9,8,12) 
        AND CF.CandidateID = CR.CandidateID
    )

)
SELECT 
    CandidateID, 
    TotalYears, 
    ExperiencesID, 
    Experience, 
    CityName, 
    StateName,
	JobTitleText
FROM RankedExperiences
WHERE RowNum = 1

GO


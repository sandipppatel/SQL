
CREATE VIEW [dbo].[VW_CandidateProfileMatrix] as
SELECT DISTINCT 
	CM.Prefix,
	CM.CandidateID,
    CM.FirstName,
    CM.LastName,
    CM.Email,
	CM.VerifiedByEmail,
	CM.Relocation,
	CM.Over18Age,
	CM.Birthdate,
	CM.ClientID,
	CM.CompanyID,
	FORMAT(CM.ProfileUpdatedOn,'yyyy-MM-dd') as ProfileUpdatedOn,
	FORMAT(CM.CreatedDate,'yyyy-MM-dd') as CreatedDate,
	FORMAT(L.LastLoginDateTime,'yyyy-MM-dd') as LastLoginDate,
	FORMAT(GREATEST(L.LastLoginDateTime,CM.CreatedDate,CM.ProfileUpdatedOn),'yyyy-MM-dd') as MaxDate,
    -- flags
    CASE 
        WHEN CM.FirstName IS NOT NULL AND CM.Email IS NOT NULL THEN 1 ELSE 0 
    END AS BasicInfo,

    CASE 
        WHEN JP.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS JobPreference,

    CASE 
        WHEN CVD.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS VoluntaryDisclosure,

    CASE 
        WHEN CR.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS ResumeUpload,

	 CASE 
        WHEN RS.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS Skills,

    CASE 
        WHEN EDU.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS Education,

    CASE 
        WHEN CEP.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS WorkExperience,

    --CASE 
    --    WHEN WEB.CandidateID IS NOT NULL THEN 1 ELSE 0 
    --END AS WebPortfolio,

    CASE 
        WHEN CAC.CandidateID IS NOT NULL THEN 1 ELSE 0 
    END AS AwardsCertifications,

    CASE 
        WHEN CPI.FileContent IS NOT NULL THEN 1 ELSE 0 
    END AS ProfilePicture,

    (
        (
            1 * CASE WHEN CM.FirstName IS NOT NULL AND CM.Email IS NOT NULL THEN 1 ELSE 0 END +
			0.5 * CASE WHEN CM.VerifiedByEmail = 1 THEN 1 ELSE 0 END +
            1 * CASE WHEN JP.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN CVD.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1.5 * CASE WHEN CR.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN RS.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN EDU.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN CEP.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN CAC.CandidateID IS NOT NULL THEN 1 ELSE 0 END +
            1 * CASE WHEN CPI.FileContent IS NOT NULL THEN 1 ELSE 0 END 
			--1 * CASE WHEN CEDT.CandidateID IS NOT NULL THEN 1 ELSE 0 END
        ) / 10.0
    ) * 100 AS ProfileCompletionPercent

FROM 
    CandidateMaster CM WITH (NOLOCK)

-- Join tables
LEFT JOIN CandidateJobtypeTxn JP WITH (NOLOCK) ON JP.CandidateID = CM.CandidateID
LEFT JOIN CandidateVoluntaryDisclosureTxn CVD WITH (NOLOCK) ON CVD.CandidateID = CM.CandidateID
LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
LEFT JOIN CandidateSkillsMaster RS WITH (NOLOCK) ON RS.CandidateID = CM.CandidateID
LEFT JOIN CandidateEducationTxn EDU WITH (NOLOCK) ON EDU.CandidateID = CM.CandidateID
LEFT JOIN CandidateEmployment CEP WITH (NOLOCK) ON CEP.CandidateID = CM.CandidateID
--LEFT JOIN CandidateDigitalProfile WEB ON WEB.CandidateID = CM.CandidateID
LEFT JOIN CandidateCertificateTxn CAC WITH (NOLOCK) ON CAC.CandidateID = CM.CandidateID
--LEFT JOIN BulkImportFileProcessing CEDT ON CEDT.CandidateID = CM.CandidateID
LEFT JOIN CandidateProfileImage CPI WITH (NOLOCK) ON CPI.CandidateID = CM.CandidateID
LEFT JOIN (
    SELECT CandidateID,
        MAX(LoginTimeStamp) AS LastLoginDateTime
    FROM CandidateLoginTxn WITH (NOLOCK)
    WHERE CandidateID > 0 GROUP BY CandidateID
 ) AS L ON L.CandidateID = CM.CandidateID

GO


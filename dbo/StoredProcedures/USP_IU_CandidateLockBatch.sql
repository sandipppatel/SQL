
CREATE PROCEDURE [dbo].[USP_IU_CandidateLockBatch]
    --=====================================================
    -- Author:       Vinay Krishna (edited for single-stage drip + full attributes + email validation + hardcoded initial PROFILE_STATUS=1)
    -- Created ON:   3rd September 2025
    -- Description:  Selects and locks a batch of stale-profile candidates for the re-engagement campaign.
    --               Focus: Missing ZIP OR no resume OR resume >3 years old.
    --               Logs to CandidateCampaignLog (Stage=0 always) to skip next runs.
    --               @Testing=1 adds 'TEST=yes' for Brevo tagging (filter/delete later).
    --               Output: Full attributes for Brevo sync (EMAIL, FIRSTNAME, etc.) + PROFILE_STATUS=Yes (always for selected pending).
    --               Email Filter: VerifiedByEmail=1 OR latest ZeroBounce='valid' (ID=1 only).
    -- Version:      15.0 (Hardcoded PROFILE_STATUS='Yes' for initial pending selection)
    --======================================================
    @BatchSize INT = 1,
    @TestCandidateIDs NVARCHAR(MAX) = NULL,
    @Testing BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validate TestCandidateIDs
        IF @TestCandidateIDs IS NOT NULL AND @TestCandidateIDs LIKE '%;%'
        BEGIN
            RAISERROR('Invalid characters detected in TestCandidateIDs parameter.', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- Materialize candidate list from @TestCandidateIDs (avoid repeated DBO.split calls)
        DECLARE @CandidateList TABLE (CandidateID INT PRIMARY KEY);
        IF @TestCandidateIDs IS NOT NULL
        BEGIN
            INSERT INTO @CandidateList (CandidateID)
            SELECT DATA FROM dbo.split(@TestCandidateIDs, ',');
        END;

        -- Step 1: Active Employees (to exclude)
        CREATE TABLE #ActiveEmployees (CandidateID INT PRIMARY KEY);

        INSERT INTO #ActiveEmployees (CandidateID)
        SELECT S.CandidateId
        FROM dbo.Selection AS S WITH (NOLOCK)
        INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
        INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
        INNER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
        INNER JOIN dbo.ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
        INNER JOIN dbo.OfferAcceptedTxn OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
        INNER JOIN dbo.OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
        INNER JOIN dbo.EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
        LEFT JOIN dbo.EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
        WHERE SS.ActionID = 7
          AND MS.ActionTaken = 7
          AND OAM.HiringStatusID = 2
          AND (
                (RM.CompanyID = 1  AND EPSD.EmploymentProjectStatusMasterID IN (1,10,11))
             OR (RM.CompanyID = 14 AND EPSD.EmploymentProjectStatusMasterID IN (1,16))
             );

        -- Step 2: Active Pipeline Candidates (to exclude)
        CREATE TABLE #ActivePipelineCandidates (CandidateID INT PRIMARY KEY);

        INSERT INTO #ActivePipelineCandidates (CandidateID)
        SELECT DISTINCT s.CandidateID
        FROM dbo.Selection s WITH (NOLOCK)
        INNER JOIN (
            SELECT SelectionID, MAX(MultipleSelectionID) AS MaxMSID
            FROM dbo.MultipleSelection WITH (NOLOCK)
            GROUP BY SelectionID
        ) latest_ms ON s.SelectionID = latest_ms.SelectionID
        INNER JOIN dbo.MultipleSelection ms WITH (NOLOCK) ON latest_ms.MaxMSID = ms.MultipleSelectionID
        WHERE ms.ActionTaken IN (3,4,5,6)
          AND ms.ActionTakenDate > DATEADD(DAY, -60, GETUTCDATE());

        -- Step 3: Candidates to process (cleaned: missing ZIP OR no resume OR old resume; + email validation filter)
        CREATE TABLE #CandidatesToProcess (CandidateID INT PRIMARY KEY);

        INSERT INTO #CandidatesToProcess (CandidateID)
        SELECT TOP (@BatchSize) C.CandidateID
        FROM dbo.CandidateMaster AS C WITH (NOLOCK)
        LEFT JOIN Beta_vw_Candidate_Address CA ON C.CandidateID = CA.CandidateID
        WHERE
            NOT EXISTS (SELECT 1 FROM dbo.CandidateFlag f WITH (NOLOCK)
                        WHERE f.FlagID IN (2,8,11,14,30)
                          AND f.CandidateID = C.CandidateID
                          AND (@TestCandidateIDs IS NULL OR EXISTS (SELECT 1 FROM @CandidateList cl WHERE cl.CandidateID = C.CandidateID)))
            AND C.FirstName NOT LIKE '%Confidential%'
            AND C.Email NOT LIKE '%@users.monster.com%'
            AND C.CompanyID = 1
            AND ISNULL(C.CountryID, CA.CountryID) = 1
            AND (
                -- Missing valid ZIP
                NOT EXISTS (SELECT 1
                            FROM dbo.CandidateContactTxn CCT WITH (NOLOCK)
                            INNER JOIN dbo.AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
                            INNER JOIN dbo.ZipCodeMaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
                            WHERE CCT.CandidateID = C.CandidateID
                              AND ZM.ZipCode IS NOT NULL
                              AND LEN(ZM.ZipCode) >= 5)
                OR
                -- No resume at all
                NOT EXISTS (SELECT 1 FROM dbo.CandidateResume CR WITH (NOLOCK)
                            WHERE CR.CandidateID = C.CandidateID)
                OR
                -- Resume older than 3 years
                EXISTS (SELECT 1
                        FROM dbo.CandidateResume CR WITH (NOLOCK)
                        WHERE CR.CandidateID = C.CandidateID
                        GROUP BY CR.CandidateID
                        HAVING MAX(CR.CreatedDate) < DATEADD(YEAR, -3, GETUTCDATE()))
            )
            AND C.Email IS NOT NULL
            AND C.Email LIKE '%_@__%.__%'
            AND NOT EXISTS (SELECT 1 FROM #ActiveEmployees AE WHERE AE.CandidateID = C.CandidateID)
            AND NOT EXISTS (SELECT 1 FROM #ActivePipelineCandidates AP WHERE AP.CandidateID = C.CandidateID)
            AND (C.ProfileUpdateDateByCandidate IS NULL OR C.ProfileUpdateDateByCandidate < DATEADD(DAY, -20, GETUTCDATE()))
            AND NOT EXISTS (SELECT 1 FROM dbo.CandidateCampaignLog L WITH (NOLOCK)
                            WHERE L.CandidateID = C.CandidateID
                              AND L.CampaignStage >= 0)
            AND (@TestCandidateIDs IS NULL OR EXISTS (SELECT 1 FROM @CandidateList cl WHERE cl.CandidateID = C.CandidateID))
            -- Email Validation Filter: Self-verified OR latest ZeroBounce='valid' (ID=1)
            AND (C.VerifiedByEmail = 1
                 OR EXISTS (
                     SELECT 1
                     FROM dbo.CandidateEmailValidationTxn CEVT WITH (NOLOCK)
                     INNER JOIN (
                         SELECT CandidateID, MAX(CreatedDate) AS MaxDate
                         FROM dbo.CandidateEmailValidationTxn WITH (NOLOCK)
                         GROUP BY CandidateID
                     ) Latest ON CEVT.CandidateID = Latest.CandidateID AND CEVT.CreatedDate = Latest.MaxDate
                     WHERE CEVT.CandidateID = C.CandidateID
                       AND CEVT.ZeroBounceStatusID = 1  -- 'valid' only
                 ))
        ORDER BY ISNULL(C.ProfileUpdateDateByCandidate, '19000101') DESC;

        -- Step 4: Log + Output (Stage=0 always; AttemptCount=0)
        CREATE TABLE #OutputData (CandidateID INT);

        INSERT INTO dbo.CandidateCampaignLog (CandidateID, CampaignStage, AttemptCount)
        OUTPUT inserted.CandidateID INTO #OutputData(CandidateID)
        SELECT CTP.CandidateID,
               0,  -- Always 0
               0   -- Starts fresh
        FROM #CandidatesToProcess CTP
        WHERE 1=1;  -- No attempt limit since no stages

        -- Final Output (expanded with full attributes + PROFILE_STATUS=1 hardcoded for all selected pending; LINKEDIN commented)
        SELECT 
            OD.CandidateID AS DB_CANDIDATE_ID,
            CM.FirstName AS FIRSTNAME,
            CM.LastName AS LASTNAME,
            CM.Email AS EMAIL,
            CM.Mobile AS PHONE,
            AM.Address1 AS ADDRESS,
            CityM.CityName AS CITY,
            StateM.StateName AS STATE,
            CountryM.CountryName AS COUNTRY,
            ZM.ZIPCode AS ZIP,
            -- CM.LinkID AS LINKEDIN,  -- Commented: Uncomment once confirmed (e.g., if it's full URL)
            SUBSTRING(CM.Email, CHARINDEX('@', CM.Email) + 1, LEN(CM.Email)) AS EMAIL_DOMAIN,
            CONCAT('https://TalentArbor.com/Login', OD.CandidateID) AS PROFILE_URL,
            'Yes' AS PROFILE_STATUS,  -- Always "Yes" for initial pending selection
            CASE WHEN @Testing = 1 THEN 'yes' ELSE 'no' END AS TEST
        FROM #OutputData OD
        INNER JOIN dbo.CandidateMaster CM WITH (NOLOCK) ON OD.CandidateID = CM.CandidateID
        LEFT JOIN dbo.CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.CandidateID
        LEFT JOIN dbo.AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
        LEFT JOIN dbo.ZipCodeMaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
        LEFT JOIN dbo.CityMaster CityM WITH (NOLOCK) ON AM.CityID = CityM.CityID
        LEFT JOIN dbo.StateMaster StateM WITH (NOLOCK) ON CityM.StateID = StateM.StateID
        LEFT JOIN dbo.CountryMaster CountryM WITH (NOLOCK) ON StateM.CountryID = CountryM.CountryID;

        -- Cleanup
        DROP TABLE #CandidatesToProcess;
        DROP TABLE #OutputData;
        DROP TABLE #ActiveEmployees;
        DROP TABLE #ActivePipelineCandidates;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END

GO


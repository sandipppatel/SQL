
CREATE PROCEDURE [dbo].[USP_GET_CandidatesForZeroBounce]
-- =============================================
-- Author:       Vinay Krishna & Gemini
-- Created On:   2025-09-24
-- Description:  Fetch a batch of candidates for ZeroBounce validation
-- Version:      2.0 (Includes all business rules)
-- =============================================
    @BatchSize INT = 5000  -- default batch size for CSV export
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        -- Step 1: Create temp table for Active Employees (to exclude)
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

        -- Step 2: Create temp table for Active Pipeline Candidates (to exclude)
        CREATE TABLE #ActivePipelineCandidates (CandidateID INT );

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

        -- Step 3: Fetch candidates for ZeroBounce
        SELECT TOP (@BatchSize)
               --C.CandidateID,
               C.Email
        FROM dbo.CandidateMaster AS C WITH (NOLOCK)
        LEFT JOIN Beta_vw_Candidate_Address CA ON C.CandidateID = CA.CandidateID
        WHERE C.VerifiedByEmail = 0  -- not already verified
          AND C.Email IS NOT NULL
          AND C.Email LIKE '%_@__%.__%'
          AND NOT EXISTS (SELECT 1 FROM dbo.CandidateFlag f WITH (NOLOCK)
                          WHERE f.CandidateID = C.CandidateID
                            AND f.FlagID IN (2,8,11,14,30)) -- DNS / DoNotEmail etc.
          AND C.FirstName NOT LIKE '%Confidential%'
          AND C.Email NOT LIKE '%@users.monster.com%'
          AND C.CompanyID = 1  -- SourcePros
          AND ISNULL(C.CountryID, CA.CountryID) = 1  -- USA
          AND NOT EXISTS (SELECT 1 FROM #ActiveEmployees AE WHERE AE.CandidateID = C.CandidateID)
          AND NOT EXISTS (SELECT 1 FROM #ActivePipelineCandidates AP WHERE AP.CandidateID = C.CandidateID)
          AND NOT EXISTS (SELECT 1 FROM dbo.CandidateEmailValidationTxn V WITH (NOLOCK) WHERE V.CandidateID = C.CandidateID) -- already validated
          AND (
                NOT EXISTS (SELECT 1
                            FROM dbo.CandidateResume CR WITH (NOLOCK)
                            WHERE CR.CandidateID = C.CandidateID)
                OR EXISTS (SELECT 1
                           FROM dbo.CandidateResume CR WITH (NOLOCK)
                           WHERE CR.CandidateID = C.CandidateID
                           GROUP BY CR.CandidateID
                           HAVING MAX(CR.CreatedDate) < DATEADD(YEAR, -3, GETUTCDATE()))
              )
          AND (
                NOT EXISTS (SELECT 1
                            FROM dbo.CandidateContactTxn CCT WITH (NOLOCK)
                            INNER JOIN dbo.AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
                            INNER JOIN dbo.ZipCodeMaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.ZipCodeID
                            WHERE CCT.CandidateID = C.CandidateID
                              AND ZM.ZipCode IS NOT NULL
                              AND LEN(LTRIM(RTRIM(ZM.ZipCode))) >= 5)
              )
        ORDER BY ISNULL(C.ProfileUpdateDateByCandidate, '19000101') DESC;

        -- Cleanup temp tables
        DROP TABLE #ActiveEmployees;
        DROP TABLE #ActivePipelineCandidates;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END

GO


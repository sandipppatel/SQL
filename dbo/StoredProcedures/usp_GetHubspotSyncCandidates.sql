
CREATE PROCEDURE dbo.usp_GetHubspotSyncCandidates
    @LastRunDate datetime = NULL,
    @IsDryRun bit = 0,
    @CompanyID tinyint = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Set default LastRunDate to 30 hours ago if not provided
    IF @LastRunDate IS NULL
        SET @LastRunDate = DATEADD(HOUR, -30, GETDATE());

    -- CTE to handle MSP (RangamCaresUser)
    WITH RankedClientHolding AS (
        SELECT 
            CH.ClientID, 
            Rcares.DisplayUserName AS RangamCaresUserName,
            ROW_NUMBER() OVER (PARTITION BY CH.ClientID ORDER BY CH.ClientID) AS RowNum
        FROM ClientHolding CH WITH(NOLOCK)
        LEFT JOIN UserMaster Rcares WITH(NOLOCK) ON Rcares.UserID = CH.RangamCareID
    ),
    -- CTE to handle candidate data with duplicate handling
    CandidateData AS (
        SELECT 
            S.SelectionID,
            CM.CandidateID,
            CM.Email AS candidateEmail,
            CM.FirstName AS candidateFirstName,
            CM.LastName AS candidateLastName,
            CASE 
                WHEN OAM.HiringStatusID IN (1, 2) 
                     AND (COALESCE(EEcalc.MaxEndDate, OAM.OfferAcceptedEndDate) IS NULL OR COALESCE(EEcalc.MaxEndDate, OAM.OfferAcceptedEndDate) >= GETDATE()) THEN 1
                WHEN COALESCE(EEcalc.MaxEndDate, OAM.OfferAcceptedEndDate) < GETDATE() THEN 0
                ELSE NULL
            END AS statusIndicator,
            JTM.JobTitleText AS jobtitle,
            CONCAT_WS(',', NULLIF(CM.Home, ''), NULLIF(CM.Mobile, ''), NULLIF(CM.Work, '')) AS contactNumber,
            CandiAddres.CityName AS candidateCity,
            RMAddress.CityName AS workCity,
            C.CountryName AS country,
            CandiAddres.ZIPCode AS candidateZIP,
            RMAddress.ZIPCode AS workZIP,
            CandiAddres.BaseAddress AS candidateAddress,
            CASE WHEN RM.IsRemoteLocation = 1 THEN 'Remote' ELSE RMAddress.BaseAddress END AS workAddress,
            CandiAddres.StateName AS candidateState,
            RMAddress.StateName AS workState,
            RangamCaresUser.RangamCaresUserName AS msp,
            ISNULL((
                SELECT TOP 1 PNM.PortalNameText
                FROM CandidatePortal CPL WITH(NOLOCK)
                INNER JOIN PortalNameMaster PNM WITH(NOLOCK) ON PNM.PortalNameID = CPL.PortalNameID
                WHERE CPL.CandidateID = CM.CandidateID
            ), '-') AS vms,
            AM.UserEmail AS accountManagerEmail,
            CL.ClientName AS clientName,
            CONVERT(VARCHAR(10), OAM.OfferAcceptedStartDate, 23) AS employmentstartdate,
            CONVERT(VARCHAR(10), COALESCE(EEcalc.MaxEndDate, OAM.OfferAcceptedEndDate), 23) AS employmentenddate,
            ISNULL((
                SELECT STRING_AGG(UniqueEmails.Email, ',')
                FROM RequirementHiringManagerTxn rhtxn_sub WITH(NOLOCK)
                LEFT JOIN (
                    SELECT DISTINCT ClientHiringManagerID, Email
                    FROM ClientHiringManagerMaster WITH(NOLOCK)
                    WHERE Email IS NOT NULL
                ) UniqueEmails ON UniqueEmails.ClientHiringManagerID = rhtxn_sub.ClientHiringManagerID
                WHERE rhtxn_sub.RequirementID = RM.RequirementID
            ), chms.Email) AS hiringManagerEmail,
            ISNULL((
                SELECT TOP 1 RCD.RequirementClientCategory
                FROM RequirementCategoryDetail RCD WITH(NOLOCK)
                WHERE RCD.RequirementID = RM.RequirementID
                ORDER BY RCD.ModifiedDate DESC, RCD.RequirementCategoryDetailID DESC
            ), CatM.CategoryName) AS requirementCategory,
            CASE WHEN RM.IsRemoteLocation = 1 THEN 'Remote' ELSE RMAddress.BaseAddress END AS workLocation,
            ISNULL(OBETUser.DisplayUserName, '--') AS onBoardingExecutive,
            ROW_NUMBER() OVER (PARTITION BY CM.Email ORDER BY CM.ModifiedDate DESC) AS RowNum
        FROM Selection S WITH(NOLOCK)
        INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID AND S.CompanyID = SS.CompanyID
        INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = S.CandidateID
        LEFT JOIN CandidateContactTxn CandiCT WITH(NOLOCK) ON CandiCT.CandidateID = CM.CandidateID
        LEFT JOIN Beta_vw_AddressDetail CandiAddres WITH(NOLOCK) ON CandiAddres.AddressID = CandiCT.AddressID
        LEFT JOIN CountryMaster C WITH(NOLOCK) ON C.CountryID = CM.CountryID
        INNER JOIN RequirementMaster RM WITH(NOLOCK) ON S.RequirementID = RM.RequirementID
        INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
        INNER JOIN ClientMaster CL WITH(NOLOCK) ON RM.ClientID = CL.ClientID
        LEFT JOIN RankedClientHolding RangamCaresUser ON RangamCaresUser.ClientID = RM.ClientID AND RangamCaresUser.RowNum = 1
        LEFT JOIN RequirementLocation RL WITH(NOLOCK) ON RL.RequirementID = S.RequirementID
        LEFT JOIN Beta_vw_AddressDetail RMAddress WITH(NOLOCK) ON RMAddress.AddressID = RL.AddressID
        LEFT JOIN CategoryMaster CatM WITH(NOLOCK) ON CatM.CategoryID = RM.CategoryID
        LEFT JOIN (
            SELECT MAX(rhtxn.ClientHiringManagerID) AS ClientHiringManagerID, RequirementID
            FROM RequirementHiringManagerTxn rhtxn WITH(NOLOCK)
            GROUP BY RequirementID
        ) hiring ON hiring.RequirementID = RM.RequirementID
        LEFT JOIN ClientHiringManagerMaster chms WITH(NOLOCK) ON chms.ClientHiringManagerID = hiring.ClientHiringManagerID
        LEFT JOIN RequirementUserTxn RUM WITH(NOLOCK) ON RUM.RequirementID = RM.RequirementID
        LEFT JOIN UserMaster AM WITH(NOLOCK) ON AM.UserID = RUM.AccountManager
        INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID = S.SelectionID
        INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
        INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
        LEFT JOIN EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
        OUTER APPLY (
            SELECT MAX(EE_sub.EmploymentExpectedEndDate) AS MaxEndDate
            FROM EmploymentEnd EE_sub WITH(NOLOCK)
            WHERE EE_sub.EmploymentOATXNID = EOTxn.EmploymentOATXNID
        ) EEcalc
        LEFT JOIN Employment E WITH(NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
        LEFT JOIN EmploymentEnd EE WITH(NOLOCK) ON EE.EmploymentOATXNID = EOTxn.EmploymentOATXNID
        LEFT JOIN OnBoardingExecutiveTxn OBETxn WITH(NOLOCK) ON OBETxn.OfferAcceptedID = OAM.OfferAcceptedID
        LEFT JOIN UserMaster OBETUser WITH(NOLOCK) ON OBETUser.UserID = OBETxn.UserID
        WHERE OAM.HiringStatusID != 3
            AND (@CompanyID IS NULL OR CM.CompanyID = @CompanyID)
            AND (CM.ModifiedDate >= @LastRunDate
                 OR OAM.ModifiedDate >= @LastRunDate
                 OR E.ModifiedDate >= @LastRunDate
                 OR EE.ModifiedDate >= @LastRunDate)
    )
    SELECT 
        CandidateID,
        candidateEmail,
        candidateFirstName,
        candidateLastName,
        statusIndicator,
        jobtitle,
        contactNumber,
        candidateCity,
        workCity,
        country,
        candidateZIP,
        workZIP,
        candidateAddress,
        workAddress,
        candidateState,
        workState,
        msp,
        vms,
        accountManagerEmail,
        clientName,
        employmentstartdate,
        employmentenddate,
        hiringManagerEmail,
        requirementCategory,
        workLocation,
        onBoardingExecutive
    FROM CandidateData
    WHERE RowNum = 1
        AND (@IsDryRun = 1 OR (candidateEmail IS NOT NULL AND candidateEmail <> ''))
    ORDER BY candidateEmail;
END;

GO


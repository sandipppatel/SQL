

CREATE PROCEDURE [dbo].[Usp_Automation_BuildJobsTable]
--=============================================
-- Author       : Vinay krishna Narne
-- Create date  : 20-11-2025
-- Modified     : 28-11-2025 (Optimization: Types, Indexes, StringAgg)
--=============================================
(
      @MaxRows INT = 3              -- How many jobs to return
    , @CandidateID INT = NULL       -- Pass this to trigger Smart Search
    , @CompanyID INT = 1            -- Default Company
    , @JobsHtmlOut NVARCHAR(MAX) OUTPUT  -- Final HTML rows
    , @TotalCountOut INT OUTPUT     -- Total jobs considered
)
AS
BEGIN
    SET NOCOUNT ON;

    /* ================================================================
       1. PREPARATION & SETUP
       ================================================================ */
    DECLARE @SiteUrl NVARCHAR(255);
    DECLARE @SystemUserID INT = 1; 

    -- Get Site URL
    SELECT TOP 1 @SiteUrl = CASE WHEN RIGHT(KeyValue,1)='/' THEN LEFT(KeyValue, LEN(KeyValue)-1) ELSE KeyValue END
    FROM dbo.AppConfig WITH (NOLOCK)
    WHERE KeyText = 'TalentArbor.SiteUrl' AND (ClientID IS NULL OR ClientID = 1);

    -- Initialize Temp Tables
    -- OPTIMIZATION: Removed MAX types where possible based on Master table definitions
    CREATE TABLE #SmartFilterResults (
          RequirementID INT
        , RequirementCode NVARCHAR(100) -- Estimated length
        , MainAddress NVARCHAR(500)     -- Safe estimate for Address
        , CityName NVARCHAR(250)        -- Matches CityMaster (500 bytes = 250 chars)
        , StateName NVARCHAR(250)       -- Matches StateMaster
        , ZIPCode VARCHAR(20)
        , JobTitleText VARCHAR(200)     -- Matches JobTitleMaster
        , ClientName VARCHAR(100)       -- Matches ClientMaster
        , CreatedDate DATETIME
        , ModifiedDate DATETIME
        , SearchString NVARCHAR(MAX)    -- Keep MAX, search strings can be long
        , RequirementUpdateClientText NVARCHAR(MAX)
        , BillRateFromClient DECIMAL(18,2) -- Changed from MONEY
        , PayRateToCandidate DECIMAL(18,2) -- Changed from MONEY
        , PayRateTypeText NVARCHAR(50)
        , RequirementCloseTentativeDate NVARCHAR(100)
        , Owners NVARCHAR(MAX)
        , TotalRejected INT
        , TotalSubmission INT
        , ReadyToSubmit INT
        , ActiveSubmission INT
        , RequiredSubmission INT
        , IsPriority BIT
        , Approved BIT
        , StatusName NVARCHAR(100)
        , DueDate DATETIME
        , IsPipelineReq BIT
        , IsVetsRequirement BIT
        , TeamLeadName NVARCHAR(200)
        , AccountManagerName NVARCHAR(200)
        , CallConfirmedOnPriorityCount INT
        , Requirement24hrswith0Submissions INT
        , Requirement24hrswithHighPriority INT
        , ApprovedCount INT
        , IsPriorityCount INT
        , Points DECIMAL(18,2)
        , ModifiedBy NVARCHAR(200)
        , MailOut INT
        , MailIn INT
        , TotalSMS INT
        , TotalCall INT
        , CallConfirmedOnPriority INT
        , TotalCount INT
        , RequirementSkills NVARCHAR(MAX)
        , PriorityComment NVARCHAR(MAX)
        , JobTypeID INT
        , AAI INT
        , TAI INT
        , RequirementDuration NVARCHAR(100)
        , RequirementOpenDate DATETIME
        , ClubName NVARCHAR(100)
        , PriorityCategoryName NVARCHAR(100)
        , ReqPriority NVARCHAR(100)
        , CreatedTime NVARCHAR(50)
        , CategoryName NVARCHAR(100)
        , ClientID INT
        , CurrencySymbol NVARCHAR(10)
        , MinPayRate DECIMAL(18,2)       -- Changed from MONEY
        , MaxPayRate DECIMAL(18,2)       -- Changed from MONEY
        , RangamSiteRequirementURl NVARCHAR(MAX)
        , CountryName NVARCHAR(100)
        , Department NVARCHAR(100)
        , HiringManagers NVARCHAR(MAX)
        , JobTypeID_2 INT
    );

    -- Table to hold the Final list of IDs we want to render
    CREATE TABLE #FinalJobsList (
        RowNum INT IDENTITY(1,1),
        RequirementID INT NOT NULL,
        SourceType VARCHAR(20) -- 'Smart' or 'Fallback'
    );

    /* ================================================================
       2. SMART SEARCH (If CandidateID is provided)
       ================================================================ */
    IF @CandidateID IS NOT NULL AND @CandidateID > 0
    BEGIN
        -- OPTIMIZATION: Use MAX for the calculation variable to prevent STRING_AGG overflow
        DECLARE @TempSearchString NVARCHAR(MAX) = ''; 
        DECLARE @CalcSearchString VARCHAR(1500) = ''; -- Matches Beta SP Input Size
        DECLARE @CalcZipCodeID INT = 0;
        
        -- A. Extract Location
        SELECT TOP 1 @CalcZipCodeID = ISNULL(AM.ZIPCodeID, 0)
        FROM CandidateContactTxn CCT WITH (NOLOCK)
        INNER JOIN AddressMaster AM WITH (NOLOCK) ON CCT.AddressID = AM.AddressID
        WHERE CCT.CandidateID = @CandidateID AND CCT.CompanyID = @CompanyID;

        -- B. Extract Skills with STRING_AGG Check
        ;WITH CandidateSkills AS (
            SELECT TOP 5 SM.SkillName
            FROM CandidateResume CR WITH (NOLOCK)
            INNER JOIN ResumeSkills RS WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
            INNER JOIN SkillDetail SD WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
            INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
            WHERE CR.CandidateID = @CandidateID AND CR.CompanyID = @CompanyID
            ORDER BY SD.LastUsed DESC, SD.YearsUsed DESC
        )
        SELECT @TempSearchString = STRING_AGG('"' + CAST(SkillName AS NVARCHAR(MAX)) + '"', ' OR ') 
        FROM CandidateSkills;
        
        -- Handle NULLs
        IF @TempSearchString IS NULL OR @TempSearchString = '' 
            SET @CalcSearchString = '""';
        ELSE
            -- Safely truncate to 1500 to fit the Beta SP parameter
            SET @CalcSearchString = CAST(LEFT(@TempSearchString, 1500) AS VARCHAR(1500));

        -- C. Call the Filter SP
        BEGIN TRY
            INSERT INTO #SmartFilterResults
            EXEC [dbo].[Beta_usp_GetAll_Requirement_Filter]
                @PageNo = 1,
                @PageSize = @MaxRows,
                @IsAllRequirement = 1,
                @SearchString = @CalcSearchString,
                @StatusID = 1, -- Open
                @ZipCodeID = @CalcZipCodeID,
                @Miles = 30, -- Default radius
                @UserID = @SystemUserID, 
                @CompanyID = @CompanyID;

            -- OPTIMIZATION: Add Clustered Index immediately after load to speed up reads
            CREATE CLUSTERED INDEX IX_SmartFilterResults_ReqID ON #SmartFilterResults(RequirementID);

            -- Add Smart matches to Final List
            INSERT INTO #FinalJobsList (RequirementID, SourceType)
            SELECT TOP (@MaxRows) RequirementID, 'Smart'
            FROM #SmartFilterResults
            ORDER BY CreatedDate DESC; 
        END TRY
        BEGIN CATCH
            -- If filter fails, proceed to fallback silently
        END CATCH
    END

    /* ================================================================
       3. FALLBACK SEARCH (Fill remaining slots)
       ================================================================ */
    DECLARE @SlotsFilled INT = (SELECT COUNT(*) FROM #FinalJobsList);
    DECLARE @SlotsRemaining INT = @MaxRows - @SlotsFilled;

    IF @SlotsRemaining > 0
    BEGIN
        INSERT INTO #FinalJobsList (RequirementID, SourceType)
        SELECT TOP (@SlotsRemaining)
              RM.RequirementID
            , 'Fallback'
        FROM dbo.RequirementMaster RM WITH (NOLOCK)
        INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
        WHERE RM.CompanyID = @CompanyID
          AND RST.StatusID = 1 -- Open Jobs Only
          AND RM.CreatedDate >= DATEADD(DAY, -180, GETDATE()) -- Last 6 months
          AND RM.RequirementID NOT IN (SELECT RequirementID FROM #FinalJobsList) 
        ORDER BY RM.CreatedDate DESC;
    END

    -- OPTIMIZATION: Add Index to final list for the HTML Generation join
    CREATE CLUSTERED INDEX IX_FinalJobsList_ReqID ON #FinalJobsList(RequirementID);

    /* ================================================================
       4. BUILD HTML (Using the Final List)
       ================================================================ */
    -- Table Variable to hold display data (Optimized Types)
    DECLARE @tblJobsData TABLE
    (
          RowNum INT IDENTITY(1,1) PRIMARY KEY
        , RequirementID INT
        , ClientID INT
        , JobTitleText VARCHAR(200)
        , Location NVARCHAR(500)
        , RemoteOptionType NVARCHAR(100)
        , Duration NVARCHAR(100)
        , JobTypeText NVARCHAR(100)
        , DepartmentName VARCHAR(100)
    );

    INSERT INTO @tblJobsData
    (RequirementID, ClientID, JobTitleText, Location, RemoteOptionType, Duration, JobTypeText, DepartmentName)
    SELECT 
          RM.RequirementID
        , RM.ClientID -- Assuming ClientID is sufficient for URL, though RM has it.
        , JT.JobTitleText
        , COALESCE(vw_Add.BaseAddress, '') AS Location
        , OTM.DisplayCaption AS RemoteOptionType
        , RM.RequirementDuration
        , JTM.JobTypeText
        , DM.DepartmentName
    FROM #FinalJobsList FJL
    INNER JOIN dbo.RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = FJL.RequirementID
    LEFT JOIN dbo.JobTitleMaster JT WITH (NOLOCK) ON JT.JobTitleID = RM.JobTitleID
    LEFT JOIN dbo.JobTypeMaster JTM WITH (NOLOCK) ON JTM.JobTypeID = RM.JobTypeID
    LEFT JOIN dbo.RemoteOptionTypeMaster OTM WITH (NOLOCK) ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
    LEFT JOIN dbo.DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID
    -- Note: Removed ClientMaster join if not displaying ClientName to save perf, 
    -- but if you need ClientName add it back.
    LEFT JOIN dbo.RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
    LEFT JOIN dbo.vw_SC_AddressDetail vw_Add WITH (NOLOCK) ON vw_Add.AddressID = RL.AddressID
    ORDER BY FJL.RowNum; 

    -- Generate HTML
    SET @JobsHtmlOut = N'';
    SET @TotalCountOut = (SELECT COUNT(*) FROM @tblJobsData);

    DECLARE @i INT = 1, @Max INT = @TotalCountOut;
    DECLARE @ReqID INT, @ClientIDLocal INT, @Title VARCHAR(200), @Loc NVARCHAR(500);
    DECLARE @Remote NVARCHAR(100), @Duration NVARCHAR(100), @JobType NVARCHAR(100), @Dept VARCHAR(100);
    DECLARE @Row1 NVARCHAR(MAX), @Row2 NVARCHAR(MAX), @Row3 NVARCHAR(MAX);

    WHILE @i <= @Max
    BEGIN
        SELECT 
              @ReqID = RequirementID, @ClientIDLocal = ClientID, @Title = JobTitleText
            , @Loc = Location, @Remote = RemoteOptionType, @Duration = Duration
            , @JobType = JobTypeText, @Dept = DepartmentName
        FROM @tblJobsData WHERE RowNum = @i;

        SET @Row1 = CASE WHEN ISNULL(@Loc,'') <> '' THEN @Loc + CASE WHEN @Remote IS NOT NULL THEN ' (' + @Remote + ')' ELSE '' END ELSE '' END;
        --SET @Row2 = CASE WHEN @Duration IS NOT NULL THEN @Duration + ', ' ELSE '' END + ISNULL(@JobType,'');
		-- Fix: Check if Duration is not NULL AND not Empty
		SET @Row2 = CASE 
                WHEN ISNULL(@Duration, '') <> '' THEN @Duration + ', ' 
                ELSE '' 
            END + ISNULL(@JobType, '');

        SET @Row3 = ISNULL(@Dept,'');

        SET @JobsHtmlOut = @JobsHtmlOut +
        '<tr><td colspan="2">' +
        '<a style="text-decoration: none;" href="' + @SiteUrl + '/JobSeekerJobs/JobDetails?rid=' + LTRIM(RTRIM(STR(@ReqID))) + '&clientid=' + LTRIM(RTRIM(STR(@ClientIDLocal))) + '">' +
        '<h3 style="color:#0C61E7;font-size:20px; margin-bottom:2px;font-weight:600;">' + ISNULL(@Title,'') + '</h3>' +
        '</a><p style="margin-bottom:10px;margin-top:2px;">';

        --IF (@Row1 <> '') SET @JobsHtmlOut = @JobsHtmlOut + '<img src="' + @SiteUrl + '/mail-images/location-icon-grey.png" />&nbsp;' + @Row1 + '<br/>';
        --IF (@Row2 <> '') SET @JobsHtmlOut = @JobsHtmlOut + '<img src="' + @SiteUrl + '/mail-images/timer-icon-grey.png" />&nbsp;' + @Row2 + '<br/>';
        --IF (@Row3 <> '') SET @JobsHtmlOut = @JobsHtmlOut + '<img src="' + @SiteUrl + '/mail-images/technology-icon-grey.png" />&nbsp;' + @Row3 + '<br/>';

		-- Explicitly set width/height. 
        -- Note: If you saved the image as 32x32 (for high-res screens), set width="16" here to scale it down.
        
        IF (@Row1 <> '') 
           SET @JobsHtmlOut = @JobsHtmlOut + 
           '<img src="' + @SiteUrl + '/mail-images/location-icon-grey.png" width="16" height="16" style="border:0; display:inline-block; vertical-align:middle;" />&nbsp;' + @Row1 + '<br/>';

        IF (@Row2 <> '') 
           SET @JobsHtmlOut = @JobsHtmlOut + 
           '<img src="' + @SiteUrl + '/mail-images/timer-icon-grey.png" width="16" height="16" style="border:0; display:inline-block; vertical-align:middle;" />&nbsp;' + @Row2 + '<br/>';

        IF (@Row3 <> '') 
           SET @JobsHtmlOut = @JobsHtmlOut + 
           '<img src="' + @SiteUrl + '/mail-images/technology-icon-grey.png" width="16" height="16" style="border:0; display:inline-block; vertical-align:middle;" />&nbsp;' + @Row3 + '<br/>';

        SET @JobsHtmlOut = @JobsHtmlOut + '</p></td></tr>';
        SET @i = @i + 1;
    END

    -- Clean up
    DROP TABLE #SmartFilterResults;
    DROP TABLE #FinalJobsList;
END

GO


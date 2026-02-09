CREATE PROCEDURE [dbo].[SP_GetGA4DashboardData]
    @CustomUserId NVARCHAR(100) = NULL,
    @Country NVARCHAR(100) = NULL,
    @Duration INT = NULL,
    @DateRange NVARCHAR(50) = NULL,
    @StartDate DATETIME = NULL,
    @EndDate DATETIME = NULL,
    @EventName NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UseSession BIT = 0;
    IF EXISTS (SELECT 1 FROM dbo.GA4SessionData)
        SET @UseSession = 1;

    DECLARE @Start DATETIME = '1900-01-01';
    DECLARE @End DATETIME = GETDATE();

    IF (@DateRange IS NOT NULL)
    BEGIN
        SET @DateRange = LOWER(@DateRange);

        IF @DateRange = 'custom' AND @StartDate IS NOT NULL AND @EndDate IS NOT NULL
            SELECT @Start = @StartDate, @End = @EndDate;
        ELSE
        BEGIN
            IF @DateRange = 'lasthour' SET @Start = DATEADD(HOUR, -1, GETDATE());
            ELSE IF @DateRange = 'today'
                SELECT @Start = CAST(GETDATE() AS DATE), @End = DATEADD(SECOND, -1, DATEADD(DAY, 1, CAST(GETDATE() AS DATE)));
            ELSE IF @DateRange = 'yesterday'
                SELECT @Start = DATEADD(DAY, -1, CAST(GETDATE() AS DATE)), @End = DATEADD(SECOND, -1, CAST(GETDATE() AS DATE));
            ELSE IF @DateRange = 'last7days' SET @Start = DATEADD(DAY, -7, GETDATE());
            ELSE IF @DateRange = 'last30days' SET @Start = DATEADD(DAY, -30, GETDATE());
            ELSE IF @DateRange = 'thismonth'
                SELECT @Start = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);
            ELSE IF @DateRange = 'lastmonth'
            BEGIN
                DECLARE @LastMonth DATE = DATEADD(MONTH, -1, GETDATE());
                SELECT @Start = DATEFROMPARTS(YEAR(@LastMonth), MONTH(@LastMonth), 1);
                SELECT @End = EOMONTH(@LastMonth);
            END
            ELSE IF @DateRange = 'last3months' SET @Start = DATEADD(MONTH, -3, GETDATE());
            ELSE IF @DateRange = 'last6months' SET @Start = DATEADD(MONTH, -6, GETDATE());
            ELSE IF @DateRange = 'lastyear' SET @Start = DATEADD(YEAR, -1, GETDATE());
        END
    END

    IF @UseSession = 1
    BEGIN
        SELECT
            GA4DataID, CustomUserId, Domain, UserType, ActionType, ClickText, AlertId,
            ClickUrl, ContactReason, FilterName, FilterType, JobContractType, JobDuration,
            JobId, JobIndustry, JobLocation, JobModeOfWork, JobOpportunitiesAvailable,
            JobPostedOn, JobTitle, PageSection, ProfileCompletionRate, ReferralUuid,
            SearchLocation, SearchTerm, SurveyCompletionRate, TrainingTitle, UserAvailability,
            UserJobTypePreference, UserPreferedCategories, UserState, UserWillingnessRelocate,
            UserWillingnessTravel, UserWorkTypePreference, UserZipcode, Uuid, EventName,
            PagePath, EventCount, EventDateTime, Country, Duration, Engagement_EventCount, Pagetitle
        FROM dbo.GA4SessionData
        WHERE (@CustomUserId IS NULL OR CustomUserId = @CustomUserId)
          AND (@Country IS NULL OR Country = @Country)
          AND (@EventName IS NULL OR EventName = @EventName)
          AND (EventDateTime BETWEEN @Start AND @End)
        ORDER BY EventDateTime ASC;

        SELECT DISTINCT CustomUserId
        FROM dbo.GA4SessionData
        WHERE CustomUserId IS NOT NULL
        ORDER BY CustomUserId;

        SELECT DISTINCT Country
        FROM dbo.GA4SessionData
        WHERE Country IS NOT NULL
        ORDER BY Country;

        SELECT DISTINCT EventName
        FROM dbo.GA4SessionData
        WHERE EventName IS NOT NULL
        ORDER BY EventName;
    END
    ELSE
    BEGIN
        SELECT
            GA4DataID, CustomUserId, Domain, UserType, ActionType, ClickText, AlertId,
            ClickUrl, ContactReason, FilterName, FilterType, JobContractType, JobDuration,
            JobId, JobIndustry, JobLocation, JobModeOfWork, JobOpportunitiesAvailable,
            JobPostedOn, JobTitle, PageSection, ProfileCompletionRate, ReferralUuid,
            SearchLocation, SearchTerm, SurveyCompletionRate, TrainingTitle, UserAvailability,
            UserJobTypePreference, UserPreferedCategories, UserState, UserWillingnessRelocate,
            UserWillingnessTravel, UserWorkTypePreference, UserZipcode, Uuid, EventName,
            PagePath, EventCount, EventDateTime, Country, Duration, Engagement_EventCount, Pagetitle
        FROM dbo.GA4EventData
        WHERE (@CustomUserId IS NULL OR CustomUserId = @CustomUserId)
          AND (@Country IS NULL OR Country = @Country)
          AND (@EventName IS NULL OR EventName = @EventName)
          AND (EventDateTime BETWEEN @Start AND @End)
        ORDER BY EventDateTime ASC;

        SELECT DISTINCT CustomUserId
        FROM dbo.GA4EventData
        WHERE CustomUserId IS NOT NULL
        ORDER BY CustomUserId;

        SELECT DISTINCT Country
        FROM dbo.GA4EventData
        WHERE Country IS NOT NULL
        ORDER BY Country;

        SELECT DISTINCT EventName
        FROM dbo.GA4EventData
        WHERE EventName IS NOT NULL
        ORDER BY EventName;
    END;
END;

GO


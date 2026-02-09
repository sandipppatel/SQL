
CREATE PROCEDURE [dbo].[SP_SaveGA4Data]
(
    @CustomUserId NVARCHAR(100),
    @Domain NVARCHAR(255),
    @UserType NVARCHAR(100),
    @ActionType NVARCHAR(100),
    @AlertId NVARCHAR(100),
    @ClickText NVARCHAR(500),
    @ClickUrl NVARCHAR(500),
    @ContactReason NVARCHAR(500),
    @FilterName NVARCHAR(255),
    @FilterType NVARCHAR(255),
    @JobContractType NVARCHAR(255),
    @JobDuration NVARCHAR(255),
    @JobId NVARCHAR(255),
    @JobIndustry NVARCHAR(255),
    @JobLocation NVARCHAR(255),
    @JobModeOfWork NVARCHAR(255),
    @JobOpportunitiesAvailable NVARCHAR(255),
    @JobPostedOn NVARCHAR(255),
    @JobTitle NVARCHAR(255),
    @PageSection NVARCHAR(255),
    @ProfileCompletionRate NVARCHAR(100),
    @ReferralUuid NVARCHAR(100),
    @SearchLocation NVARCHAR(255),
    @SearchTerm NVARCHAR(255),
    @SurveyCompletionRate NVARCHAR(100),
    @TrainingTitle NVARCHAR(255),
    @UserAvailability NVARCHAR(255),
    @UserJobTypePreference NVARCHAR(255),
    @UserPreferedCategories NVARCHAR(MAX),
    @UserState NVARCHAR(255),
    @UserWillingnessRelocate NVARCHAR(50),
    @UserWillingnessTravel NVARCHAR(50),
    @UserWorkTypePreference NVARCHAR(255),
    @UserZipcode NVARCHAR(50),
    @Uuid NVARCHAR(100),
    @EventName NVARCHAR(255),
    @PagePath NVARCHAR(500),
    @EventCount INT,
    @EventDateTime DATETIME,
    @Country NVARCHAR(100),
    @Duration INT,
    @Engagement_EventCount NVARCHAR(100),
    @Pagetitle NVARCHAR(255)
)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO GA4SessionData
    (
        CustomUserId, Domain, UserType, ActionType, AlertId, ClickText, ClickUrl,
        ContactReason, FilterName, FilterType, JobContractType, JobDuration, JobId,
        JobIndustry, JobLocation, JobModeOfWork, JobOpportunitiesAvailable, JobPostedOn,
        JobTitle, PageSection, ProfileCompletionRate, ReferralUuid, SearchLocation,
        SearchTerm, SurveyCompletionRate, TrainingTitle, UserAvailability,
        UserJobTypePreference, UserPreferedCategories, UserState,
        UserWillingnessRelocate, UserWillingnessTravel, UserWorkTypePreference,
        UserZipcode, Uuid, EventName, PagePath, EventCount, EventDateTime,
        Country, Duration, Engagement_EventCount, Pagetitle
    )
    VALUES
    (
        @CustomUserId, @Domain, @UserType, @ActionType, @AlertId, @ClickText, @ClickUrl,
        @ContactReason, @FilterName, @FilterType, @JobContractType, @JobDuration, @JobId,
        @JobIndustry, @JobLocation, @JobModeOfWork, @JobOpportunitiesAvailable, @JobPostedOn,
        @JobTitle, @PageSection, @ProfileCompletionRate, @ReferralUuid, @SearchLocation,
        @SearchTerm, @SurveyCompletionRate, @TrainingTitle, @UserAvailability,
        @UserJobTypePreference, @UserPreferedCategories, @UserState,
        @UserWillingnessRelocate, @UserWillingnessTravel, @UserWorkTypePreference,
        @UserZipcode, @Uuid, @EventName, @PagePath, @EventCount, @EventDateTime,
        @Country, @Duration, @Engagement_EventCount, @Pagetitle
    );
END;

GO


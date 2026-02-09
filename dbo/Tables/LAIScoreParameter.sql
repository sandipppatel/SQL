CREATE TABLE [dbo].[LAIScoreParameter] (
    [LAIScoreParameterID]                INT              IDENTITY (1, 1) NOT NULL,
    [AutismPrevalence]                   DECIMAL (5, 2)   NULL,
    [AutismPrevalencePercentile]         DECIMAL (5, 2)   NULL,
    [UniversityWithDisability]           DECIMAL (5, 2)   NULL,
    [UniversityWithDisabilityPercentile] DECIMAL (5, 2)   NULL,
    [SpecialitySchools]                  DECIMAL (5, 2)   NULL,
    [SpecialitySchoolsPercentile]        DECIMAL (5, 2)   NULL,
    [SupportAgencies]                    DECIMAL (5, 2)   NULL,
    [SupportAgenciesPercentile]          DECIMAL (5, 2)   NULL,
    [ExistingHiringPrograms]             DECIMAL (5, 2)   NULL,
    [ExistingHiringProgramsPercentile]   DECIMAL (5, 2)   NULL,
    [CESPState]                          DECIMAL (5, 2)   NULL,
    [CESPStatePercentile]                DECIMAL (5, 2)   NULL,
    [CARFCityState]                      DECIMAL (5, 2)   NULL,
    [CARFCityStatePercentile]            DECIMAL (5, 2)   NULL,
    [APSEChapterState]                   DECIMAL (5, 2)   NULL,
    [APSEChapterStatePercentile]         DECIMAL (5, 2)   NULL,
    [DisabilityInAffiliate]              DECIMAL (5, 2)   NULL,
    [DisabilityInAffiliatePercentile]    DECIMAL (5, 2)   NULL,
    [ManualScoring]                      DECIMAL (5, 2)   NULL,
    [ManualScoringPercentile]            DECIMAL (5, 2)   NULL,
    [StateScore]                         DECIMAL (5, 2)   NULL,
    [CityScore]                          DECIMAL (5, 2)   NULL,
    [OverAllWeightageSectionA]           DECIMAL (5, 2)   NULL,
    [OverAllWeightageSectionB]           DECIMAL (5, 2)   NULL,
    [CreatedDate]                        DATETIME         NULL,
    [CreatedBy]                          INT              NULL,
    [ModifiedDate]                       DATETIME         NULL,
    [ModifiedBy]                         INT              NULL,
    [ISActive]                           BIT              NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_LAIScoreParameter] PRIMARY KEY CLUSTERED ([LAIScoreParameterID] ASC) WITH (FILLFACTOR = 90)
);


GO




CREATE PROCEDURE [Usp_ML_GetLAIWeightage] 

/*
Author		: Sandip PAtel.
Updated On	: 13/Nov/2020
Description	: Get LAI Scoring Information
Parameters	: 
*/

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT TOP 1 AutismPrevalence,
                          AutismPrevalencePercentile,
                          UniversityWithDisability,
                          UniversityWithDisabilityPercentile,
                          SpecialitySchools,
                          SpecialitySchoolsPercentile,
                          SupportAgencies,
                          SupportAgenciesPercentile,
                          ExistingHiringPrograms,
                          ExistingHiringProgramsPercentile,
                          CESPState,
                          CESPStatePercentile,
                          CARFCityState,
                          CARFCityStatePercentile,
                          APSEChapterState,
                          APSEChapterStatePercentile,
                          DisabilityInAffiliate,
                          DisabilityInAffiliatePercentile,
                          ManualScoring,
                          ManualScoringPercentile,
                          StateScore,
                          CityScore,
                         OverAllWeightSectionA AS OverAllWeightageSectionA,
                          OverAllWeightSectionB AS OverAllWeightageSectionB
             FROM LAIScoreConfiguration
             WHERE ISActive = 1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO


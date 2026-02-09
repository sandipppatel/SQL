CREATE TABLE [dbo].[CandidateProfessionalExperienceDetails] (
    [CandidateProfessionalExperienceDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [AverageStay]                              INT              NULL,
    [GapPeriod]                                VARCHAR (1000)   NULL,
    [Achievements]                             VARCHAR (2000)   NULL,
    [LinkedInProfileUrl]                       VARCHAR (250)    NULL,
    [Certification]                            VARCHAR (MAX)    NULL,
    [ExperiencesID]                            INT              NULL,
    [CreatedBy]                                INT              NULL,
    [CreatedOrModifiedDate]                    DATETIME         NULL,
    [CompanyID]                                TINYINT          NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateProfessionalExperienceDetails] PRIMARY KEY CLUSTERED ([CandidateProfessionalExperienceDetailsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateProfessionalExperienceDetails_ExperiencesID_CompanyID]
    ON [dbo].[CandidateProfessionalExperienceDetails]([ExperiencesID] ASC, [CompanyID] ASC)
    INCLUDE([CandidateProfessionalExperienceDetailsID], [AverageStay], [GapPeriod], [Achievements], [LinkedInProfileUrl], [Certification]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


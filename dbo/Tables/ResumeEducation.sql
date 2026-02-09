CREATE TABLE [dbo].[ResumeEducation] (
    [CandidateEducationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DegreeName]           VARCHAR (255)    NULL,
    [InstitutionName]      VARCHAR (255)    NULL,
    [EducationDetails]     VARCHAR (MAX)    NULL,
    [PassingYear]          SMALLINT         NULL,
    [IsGraduate]           BIT              CONSTRAINT [DF_ResumeEducation_IsGraduate] DEFAULT ((1)) NOT NULL,
    [Major]                VARCHAR (50)     NULL,
    [Minor]                VARCHAR (50)     NULL,
    [ResumeID]             INT              NOT NULL,
    [Address1]             VARCHAR (200)    NULL,
    [ZIPCodeID]            INT              NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_ResumeEducation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [MedicalDegree]        VARCHAR (255)    NULL,
    [DegreeAbrreviation]   VARCHAR (255)    NULL,
    [DegreeType]           VARCHAR (255)    NULL,
    [Grade]                NVARCHAR (100)   NULL,
    [StartDate]            DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [IsActive]             BIT              NULL,
    [IsEnrolledNow]        BIT              NULL,
    [ListofAttendedEdu]    VARCHAR (MAX)    NULL,
    [HighestDegreeID]      INT              NULL,
    CONSTRAINT [PK_ResumeEducation] PRIMARY KEY CLUSTERED ([CandidateEducationID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ResumeEducation_CandidateResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[CandidateResume] ([ResumeID]),
    CONSTRAINT [FK_ResumeEducation_ZIPCodeMaster] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ResumeEducation_ResumeID]
    ON [dbo].[ResumeEducation]([ResumeID] DESC)
    INCLUDE([DegreeName]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_DegreeName]
    ON [dbo].[ResumeEducation]([DegreeName] ASC)
    INCLUDE([ResumeID]) WITH (FILLFACTOR = 90);


GO


CREATE TABLE [dbo].[ResumeEducation_Backup25Jan2021] (
    [CandidateEducationID] INT              IDENTITY (1, 1) NOT NULL,
    [DegreeName]           VARCHAR (255)    NULL,
    [InstitutionName]      VARCHAR (255)    NULL,
    [EducationDetails]     VARCHAR (MAX)    NULL,
    [PassingYear]          SMALLINT         NULL,
    [IsGraduate]           BIT              NOT NULL,
    [Major]                VARCHAR (50)     NULL,
    [Minor]                VARCHAR (50)     NULL,
    [ResumeID]             INT              NOT NULL,
    [Address1]             VARCHAR (200)    NULL,
    [ZIPCodeID]            INT              NULL,
    [CompanyID]            TINYINT          NOT NULL,
    [MedicalDegree]        VARCHAR (255)    NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL
);


GO


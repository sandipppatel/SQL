CREATE TABLE [dbo].[Bender] (
    [LastName]             NVARCHAR (255)   NULL,
    [FirstName]            NVARCHAR (255)   NULL,
    [CandidateSource]      NVARCHAR (255)   NULL,
    [Email]                NVARCHAR (255)   NULL,
    [PrimaryPhone]         FLOAT (53)       NULL,
    [City]                 NVARCHAR (255)   NULL,
    [StateProvince]        NVARCHAR (255)   NULL,
    [ZipCode]              FLOAT (53)       NULL,
    [Country]              NVARCHAR (255)   NULL,
    [DegreePursuing]       NVARCHAR (255)   NULL,
    [Major]                NVARCHAR (255)   NULL,
    [UniversitySchool]     NVARCHAR (255)   NULL,
    [GraduationDate]       DATETIME         NULL,
    [OldDegree]            NVARCHAR (255)   NULL,
    [OldMajor]             NVARCHAR (255)   NULL,
    [OldUniversitySchool]  NVARCHAR (255)   NULL,
    [OldGraduationDate]    DATETIME         NULL,
    [Requires Sponsorship] NVARCHAR (255)   NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL
);


GO


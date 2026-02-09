CREATE TABLE [dbo].[CandidateReport] (
    [Last Name]            NVARCHAR (255)   NULL,
    [First Name]           NVARCHAR (255)   NULL,
    [Email]                NVARCHAR (255)   NULL,
    [Primary Phone]        FLOAT (53)       NULL,
    [City]                 NVARCHAR (255)   NULL,
    [StateProvince]        NVARCHAR (255)   NULL,
    [Zip Code]             FLOAT (53)       NULL,
    [Country]              NVARCHAR (255)   NULL,
    [Degree Pursuing]      NVARCHAR (255)   NULL,
    [Major]                NVARCHAR (255)   NULL,
    [UniversitySchool]     NVARCHAR (255)   NULL,
    [Graduation Date]      DATETIME         NULL,
    [Requires Sponsorship] NVARCHAR (255)   NULL,
    [Expressed Interest]   NVARCHAR (255)   NULL,
    [Resume]               NVARCHAR (255)   NULL,
    [Notes]                NVARCHAR (255)   NULL,
    [Registered Date]      DATETIME         NULL,
    [Areas of Interest]    NVARCHAR (255)   NULL,
    [Willing to Relocate]  NVARCHAR (255)   NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL
);


GO


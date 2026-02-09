CREATE TABLE [dbo].[Sartaj_ExperienceDetail] (
    [ExperienceDetailID] INT              NOT NULL,
    [TotalYears]         NUMERIC (5, 2)   NULL,
    [USExperience]       NUMERIC (5, 2)   NULL,
    [Notes]              VARCHAR (MAX)    NULL,
    [ExperiencesID]      INT              NOT NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO


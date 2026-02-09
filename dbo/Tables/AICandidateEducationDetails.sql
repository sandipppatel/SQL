CREATE TABLE [dbo].[AICandidateEducationDetails] (
    [EducationDetailID]  INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [Degree]             VARCHAR (255)    NULL,
    [InstituteName]      VARCHAR (255)    NULL,
    [Location]           VARCHAR (255)    NULL,
    [DegreeAbrreviation] VARCHAR (255)    NULL,
    [DegreeType]         VARCHAR (255)    NULL,
    [Grade]              NVARCHAR (50)    NULL,
    [StartDate]          VARCHAR (20)     NULL,
    [EndDate]            VARCHAR (20)     NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EducationDetailID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO


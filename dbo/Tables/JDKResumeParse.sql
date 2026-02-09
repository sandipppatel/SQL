CREATE TABLE [dbo].[JDKResumeParse] (
    [JDKResumeParseID] INT              IDENTITY (1, 1) NOT NULL,
    [ResumeID]         INT              NOT NULL,
    [FirstName]        VARCHAR (50)     NULL,
    [MiddleName]       VARCHAR (30)     NULL,
    [LastName]         VARCHAR (50)     NULL,
    [University]       VARCHAR (255)    NULL,
    [Degree]           VARCHAR (255)    NULL,
    [Designation]      VARCHAR (MAX)    NULL,
    [TotalExp]         INT              NULL,
    [Skills]           VARCHAR (MAX)    NULL,
    [Summary]          VARCHAR (MAX)    NULL,
    [Resume_Date]      DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JDKResumeParse] PRIMARY KEY CLUSTERED ([JDKResumeParseID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_JDKResumeParse_CandidateResume] FOREIGN KEY ([ResumeID]) REFERENCES [dbo].[CandidateResume] ([ResumeID])
);


GO


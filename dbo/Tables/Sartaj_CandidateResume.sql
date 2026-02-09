CREATE TABLE [dbo].[Sartaj_CandidateResume] (
    [SrNo]              BIGINT           NULL,
    [ResumeID]          INT              NOT NULL,
    [ResumeContent]     VARCHAR (MAX)    NULL,
    [HTMLResumeContent] VARCHAR (MAX)    NULL,
    [SourceName]        VARCHAR (14)     NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL
);


GO


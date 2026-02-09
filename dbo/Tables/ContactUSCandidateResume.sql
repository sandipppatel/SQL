CREATE TABLE [dbo].[ContactUSCandidateResume] (
    [ContactUSCandidateResumeID] INT              IDENTITY (1, 1) NOT NULL,
    [FileName]                   VARCHAR (300)    NULL,
    [FileExtension]              VARCHAR (10)     NULL,
    [FileType]                   VARCHAR (255)    NULL,
    [FileContent]                VARBINARY (MAX)  NOT NULL,
    [ResumeContent]              VARCHAR (MAX)    NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NOT NULL,
    [ContactUsId]                INT              NOT NULL,
    [CompanyID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ContactUSCandidateResumeID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ContactUsId]) REFERENCES [dbo].[ContactUsMaster] ([ContactUsId]),
    FOREIGN KEY ([ContactUsId]) REFERENCES [dbo].[ContactUsMaster] ([ContactUsId])
);


GO


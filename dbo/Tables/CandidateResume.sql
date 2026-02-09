CREATE TABLE [dbo].[CandidateResume] (
    [ResumeID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ResumeLabel]   VARCHAR (100)    NULL,
    [ResumeContent] VARCHAR (MAX)    NULL,
    [CreatedDate]   DATETIME         NULL,
    [CandidateID]   INT              NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_CandidateResume_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateResume] PRIMARY KEY CLUSTERED ([ResumeID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateResume_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateResume_CreatedDate]
    ON [dbo].[CandidateResume]([CompanyID] ASC, [CreatedDate] ASC)
    INCLUDE([ResumeID], [CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_LinkID]
    ON [dbo].[CandidateResume]([LinkID] ASC);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateResume_CandidateID]
    ON [dbo].[CandidateResume]([CandidateID] DESC)
    INCLUDE([CreatedDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[CandidateResume]
    ([ResumeContent] LANGUAGE 1033)
    KEY INDEX [PK_CandidateResume]
    ON [CandidateResume];


GO


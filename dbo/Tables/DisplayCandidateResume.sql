CREATE TABLE [dbo].[DisplayCandidateResume] (
    [DisplayCandidateResumeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [HTMLResumeContent]        VARCHAR (MAX)    NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_DisplayCandidateResume_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_DisplayCandidateResumeID] PRIMARY KEY CLUSTERED ([DisplayCandidateResumeID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_DisplayCandidateResume_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [IX_DisplayCandidateResume_CandidateID]
    ON [dbo].[DisplayCandidateResume]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[DisplayCandidateResume]
    ([HTMLResumeContent] LANGUAGE 1033)
    KEY INDEX [pk_DisplayCandidateResumeID]
    ON [CandidateHTMLResumeCatalog];


GO


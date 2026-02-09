CREATE TABLE [dbo].[CandidateEducationTxn] (
    [CandidateEducationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]             INT              NOT NULL,
    [SchoolName]              VARCHAR (250)    NOT NULL,
    [DegreeName]              VARCHAR (250)    NULL,
    [AreaOfStudy]             VARCHAR (250)    NULL,
    [Description]             VARCHAR (500)    NULL,
    [StartDate]               DATETIME         NULL,
    [EndDate]                 DATETIME         NULL,
    [Address]                 VARCHAR (250)    NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEducationTxn] PRIMARY KEY CLUSTERED ([CandidateEducationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateEducationTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[CandidateEducationTxn]([CandidateID] ASC) WITH (FILLFACTOR = 90);


GO


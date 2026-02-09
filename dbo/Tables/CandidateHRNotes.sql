CREATE TABLE [dbo].[CandidateHRNotes] (
    [CandidateHRNotesId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [HRNotes]            VARCHAR (MAX)    NOT NULL,
    [CreatedDateTime]    DATETIME         CONSTRAINT [DF_CandidateHRNotes_CreatedDateTime] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [NewHRNotes]         VARCHAR (MAX)    NULL,
    CONSTRAINT [PK_CandidateHRNotes] PRIMARY KEY CLUSTERED ([CandidateHRNotesId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateHRNotes_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateHRNotes_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[CandidateHRNotes]([CandidateID] ASC) WITH (FILLFACTOR = 90);


GO


CREATE TABLE [dbo].[CandidateNotes] (
    [CandidateNotesID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]      INT              NULL,
    [Notes]            VARCHAR (MAX)    NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_CandidateNotes_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CreatedBy]        INT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateNotes] PRIMARY KEY CLUSTERED ([CandidateNotesID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateNotes_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateID]
    ON [dbo].[CandidateNotes]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


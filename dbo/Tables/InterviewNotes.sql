CREATE TABLE [dbo].[InterviewNotes] (
    [InterviewNoteID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Notes]           VARCHAR (MAX)    NULL,
    [InterviewID]     INT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_InterviewNotes_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewNotes] PRIMARY KEY CLUSTERED ([InterviewNoteID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewNotes_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_InterviewNotes_InterviewID]
    ON [dbo].[InterviewNotes]([InterviewID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


CREATE TABLE [dbo].[CandidateUserNotes] (
    [CandidateUserNotesId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [UserNotes]            VARCHAR (MAX)    NOT NULL,
    [CreatedDateTime]      DATETIME         CONSTRAINT [DF_CandidateUserNotes_CreatedDateTime] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateUserNotes] PRIMARY KEY CLUSTERED ([CandidateUserNotesId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateUserNotes_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateUserNotes_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


CREATE TABLE [dbo].[CandidateProgramTeamNotes] (
    [CandidateProgramTeamNotesId] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [ProgramTeamNotes]            VARCHAR (MAX)    NOT NULL,
    [CreatedDateTime]             DATETIME         CONSTRAINT [DF_CandidateProgramTeamNotes_CreatedDateTime] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [NewProgramTeamNotes]         VARCHAR (MAX)    NULL,
    CONSTRAINT [PK_CandidateProgramTeamNotes] PRIMARY KEY CLUSTERED ([CandidateProgramTeamNotesId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateProgramTeamNotes_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateProgramTeamNotes_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


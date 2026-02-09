CREATE TABLE [dbo].[CandidateRaceTxn] (
    [CandidateRaceTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [HumanRaceID]        INT              NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRaceTxn] PRIMARY KEY CLUSTERED ([CandidateRaceTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID])
);


GO


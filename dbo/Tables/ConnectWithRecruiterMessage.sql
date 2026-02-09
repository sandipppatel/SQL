CREATE TABLE [dbo].[ConnectWithRecruiterMessage] (
    [MessageID]     INT              IDENTITY (1, 1) NOT NULL,
    [CustomMessage] VARCHAR (1000)   NULL,
    [CandidateID]   INT              NULL,
    [RequirementID] INT              NULL,
    [MSGDate]       DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([MessageID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO


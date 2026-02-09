CREATE TABLE [dbo].[UserFavouriteTxn] (
    [UserFavouriteTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [CandidateID]        INT              NOT NULL,
    [UserID]             INT              NOT NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([UserFavouriteTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateMaster_UserFavouriteTxn] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_RequirementMaster_UserFavouriteTxn] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO


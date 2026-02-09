CREATE TABLE [dbo].[JobPostTxn] (
    [JobPostTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]   INT              NOT NULL,
    [JobcollectionID] INT              NOT NULL,
    [TalentChannelID] INT              NOT NULL,
    [PostDate]        DATETIME         NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([JobPostTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([JobcollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    FOREIGN KEY ([JobcollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID]),
    CONSTRAINT [FK__JobPostTx__Talen__7B1D556B] FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID])
);


GO


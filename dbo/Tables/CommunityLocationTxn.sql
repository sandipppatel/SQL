CREATE TABLE [dbo].[CommunityLocationTxn] (
    [CommunityLocationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityClientID]      INT              NOT NULL,
    [CommunityLocationID]    INT              NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityLocationTxn] PRIMARY KEY CLUSTERED ([CommunityLocationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityLocationTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityLocationTxn_CommunityLocationMaster] FOREIGN KEY ([CommunityLocationID]) REFERENCES [dbo].[CommunityLocationMaster] ([CommunityLocationID])
);


GO


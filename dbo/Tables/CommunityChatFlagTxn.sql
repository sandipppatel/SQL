CREATE TABLE [dbo].[CommunityChatFlagTxn] (
    [CommunityChatFlagTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityChatID]        INT              NOT NULL,
    [CommunityMemberID]      INT              NOT NULL,
    [ChatFlagType]           INT              NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityChatFlagTxn] PRIMARY KEY CLUSTERED ([CommunityChatFlagTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO


CREATE TABLE [dbo].[ClientTalentChannelTxn] (
    [ClientTalentChannelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                 INT              NOT NULL,
    [TalentChannelID]          INT              NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [ModifiedBy]               INT              NULL,
    [ModifiedDate]             DATETIME         NULL,
    [IsActive]                 BIT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientTalentChannelTxn] PRIMARY KEY CLUSTERED ([ClientTalentChannelTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientTalentChannelTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientTalentChannelTxn_TalentChannel] FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID])
);


GO


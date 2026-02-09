CREATE TABLE [dbo].[RequirementTalentChannelTxn] (
    [RequirementTalentChannelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]                 INT              NOT NULL,
    [TalentChannelID]               INT              NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [CreatedDate]                   DATETIME         NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementTalentChannelTxn] PRIMARY KEY CLUSTERED ([RequirementTalentChannelTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementTalentChannelTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementTalentChannelTxn_TalentChannel] FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID])
);


GO


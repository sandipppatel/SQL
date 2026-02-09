CREATE TABLE [dbo].[RequirementMappingTxn] (
    [RequirementMappingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NULL,
    [ParentRequirementID]     INT              NULL,
    [TalentChannelID]         INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Requirem__6D36CC6F69B17265] PRIMARY KEY CLUSTERED ([RequirementMappingTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TalentChannelID] FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID])
);


GO


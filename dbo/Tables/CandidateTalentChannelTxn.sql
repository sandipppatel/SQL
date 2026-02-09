CREATE TABLE [dbo].[CandidateTalentChannelTxn] (
    [CandidateTalentChannelTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [TalentChannelID]             INT              NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTalentChannelTxn] PRIMARY KEY CLUSTERED ([CandidateTalentChannelTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateTalentChannelTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateTalentChannelTxn_TalentChannel] FOREIGN KEY ([TalentChannelID]) REFERENCES [dbo].[TalentChannel] ([TalentChannelID])
);


GO


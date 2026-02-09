CREATE TABLE [dbo].[CandidateLanguageFluencyTxn] (
    [CandidateLanguageFluencyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateLanguageFluencyID]    INT              NOT NULL,
    [LanguageID]                    TINYINT          NULL,
    [FluencyLevelID]                TINYINT          NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateLanguageFluencyTxn] PRIMARY KEY CLUSTERED ([CandidateLanguageFluencyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateLanguageFluencyTxn_FluencyLevelMaster] FOREIGN KEY ([FluencyLevelID]) REFERENCES [dbo].[FluencyLevelMaster] ([FluencyLevelID]),
    CONSTRAINT [FK_CandidateLanguageFluencyTxn_LanguageMaster] FOREIGN KEY ([LanguageID]) REFERENCES [dbo].[LanguageMaster] ([LanguageID])
);


GO


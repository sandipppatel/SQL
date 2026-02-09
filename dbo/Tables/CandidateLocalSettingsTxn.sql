CREATE TABLE [dbo].[CandidateLocalSettingsTxn] (
    [CandidateLocalSettingsTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                 INT              NOT NULL,
    [LanguageID]                  INT              NULL,
    [TimeZoneID]                  INT              NULL,
    [DateFormat]                  VARCHAR (50)     NULL,
    [TimeFormat]                  VARCHAR (50)     NULL,
    [CompanyID]                   INT              NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateLocalSettingsTxn] PRIMARY KEY CLUSTERED ([CandidateLocalSettingsTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateLocalSettingsTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateLocalSettingsTxn_TimeZone] FOREIGN KEY ([TimeZoneID]) REFERENCES [dbo].[Timezone] ([Id])
);


GO


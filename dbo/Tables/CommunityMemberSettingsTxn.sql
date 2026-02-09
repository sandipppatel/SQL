CREATE TABLE [dbo].[CommunityMemberSettingsTxn] (
    [CommunityMemberSettingsTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]            INT              NOT NULL,
    [LanguageID]                   TINYINT          NULL,
    [TimeZoneID]                   INT              NULL,
    [DateFormat]                   VARCHAR (50)     NULL,
    [TimeFormat]                   VARCHAR (50)     NULL,
    [CompanyID]                    INT              NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberSettingsTxn] PRIMARY KEY CLUSTERED ([CommunityMemberSettingsTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberSettingsTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberSettingsTxn_LanguageMaster] FOREIGN KEY ([LanguageID]) REFERENCES [dbo].[LanguageMaster] ([LanguageID]),
    CONSTRAINT [FK_CommunityMemberSettingsTxn_TimeZone] FOREIGN KEY ([TimeZoneID]) REFERENCES [dbo].[Timezone] ([Id])
);


GO


CREATE TABLE [dbo].[CommunityMemberNotificationPreferencesTxn] (
    [CommunityMemberNotificationPreferencesTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]                           INT              NOT NULL,
    [CommunityNotificationPreferencesID]          INT              NOT NULL,
    [CreatedDate]                                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [IsActive]                                    BIT              NOT NULL,
    [LinkID]                                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberNotificationPreferencesTxn] PRIMARY KEY CLUSTERED ([CommunityMemberNotificationPreferencesTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberNotificationPreferencesTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberNotificationPreferencesTxn_CommunityNotificationPreferencesMaster] FOREIGN KEY ([CommunityNotificationPreferencesID]) REFERENCES [dbo].[CommunityNotificationPreferencesMaster] ([CommunityNotificationPreferencesID])
);


GO


CREATE TABLE [dbo].[CommunityNotificationPreferencesMaster] (
    [CommunityNotificationPreferencesID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityNotificationPreferencesText] VARCHAR (250)    NOT NULL,
    [CreatedDate]                          DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityNotificationPreferencesMaster] PRIMARY KEY CLUSTERED ([CommunityNotificationPreferencesID] ASC) WITH (FILLFACTOR = 90)
);


GO


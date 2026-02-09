CREATE TABLE [dbo].[TurnOffNotificationTxn] (
    [TurnOffNotificationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [NotificationKeyID]        INT              NOT NULL,
    [NotificationType]         INT              NOT NULL,
    [CommunityMemberID]        INT              NOT NULL,
    [IsTurnOff]                BIT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TurnOffNotificationTxn] PRIMARY KEY CLUSTERED ([TurnOffNotificationTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TurnOffNotificationTxn_CommunityMemberMAster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO


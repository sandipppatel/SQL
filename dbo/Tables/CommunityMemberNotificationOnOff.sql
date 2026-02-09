CREATE TABLE [dbo].[CommunityMemberNotificationOnOff] (
    [CommunityMemberNotificationOnOffID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]                  INT              NOT NULL,
    [IsOn]                               BIT              CONSTRAINT [DF_CommunityMemberNotificationOnOff_IsOn] DEFAULT ((1)) NOT NULL,
    [OnDatetime]                         DATETIME         NOT NULL,
    [OffDatetime]                        DATETIME         NULL,
    [CommunityGroupID]                   INT              NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberNotificationOnOff] PRIMARY KEY CLUSTERED ([CommunityMemberNotificationOnOffID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberNotificationOnOff_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityMemberNotificationOnOff_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO


CREATE TABLE [dbo].[PortalDailyLimit] (
    [DailyLimitID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DailyLimit]    INT              NOT NULL,
    [DailyView]     INT              NOT NULL,
    [DailyViewDate] DATE             NOT NULL,
    [PortalID]      INT              NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_PortalDailyLimit_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MonsterDailyLimit] PRIMARY KEY CLUSTERED ([DailyLimitID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_PortalDailyLimit_PortalId]
    ON [dbo].[PortalDailyLimit]([PortalID] ASC, [CompanyID] ASC)
    INCLUDE([DailyLimit], [DailyView], [DailyViewDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


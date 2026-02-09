CREATE TABLE [dbo].[SubscribeScoreScheduleTxn] (
    [SubscribeScoreScheduleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ScheduleId]                  INT              NULL,
    [SubscribeScoreID]            INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SubscribeScoreScheduleTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId]),
    FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId]),
    FOREIGN KEY ([SubscribeScoreID]) REFERENCES [dbo].[SubscribeScore] ([SubscribeScoreID]),
    FOREIGN KEY ([SubscribeScoreID]) REFERENCES [dbo].[SubscribeScore] ([SubscribeScoreID])
);


GO


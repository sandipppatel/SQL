CREATE TABLE [dbo].[ScheduleJob] (
    [JobId]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobName]     VARCHAR (250)    NOT NULL,
    [JobType]     INT              CONSTRAINT [DF_Job_JobType] DEFAULT ((1)) NOT NULL,
    [ScheduleId]  INT              NULL,
    [CommandText] VARCHAR (255)    NULL,
    [LastRunTime] DATETIME         NULL,
    [LastStatus]  VARCHAR (250)    NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_ScheduleJob_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Job] PRIMARY KEY CLUSTERED ([JobId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_Subscription_SubscriptionSchedule] FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId])
);


GO


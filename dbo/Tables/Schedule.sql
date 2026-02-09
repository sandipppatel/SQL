CREATE TABLE [dbo].[Schedule] (
    [ScheduleId]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ScheduleName]     VARCHAR (250)    NOT NULL,
    [IsPublic]         BIT              CONSTRAINT [DF_Schedule_IsPublic] DEFAULT ((1)) NOT NULL,
    [ScheduleType]     VARCHAR (20)     CONSTRAINT [DF_SubscriptionSchedule_ScheduleType] DEFAULT ('D') NOT NULL,
    [StartDate]        SMALLDATETIME    NULL,
    [EndDate]          SMALLDATETIME    NULL,
    [StartHour]        SMALLINT         NULL,
    [StartMin]         SMALLINT         NULL,
    [EveryHour]        INT              NULL,
    [EveryMinute]      SMALLINT         NULL,
    [WeekOfMonth]      CHAR (1)         NULL,
    [RepeatDays]       INT              NULL,
    [RepeatWeeks]      SMALLINT         NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_Schedule_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ScheduleAuto]     BIT              DEFAULT ((1)) NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    [IsIndicatorAlert] BIT              NULL,
    CONSTRAINT [PK_Schedule] PRIMARY KEY CLUSTERED ([ScheduleId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


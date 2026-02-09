CREATE TABLE [dbo].[ScheduleWeek] (
    [ScheduleId] INT              NOT NULL,
    [WeekDayId]  SMALLINT         NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_ScheduleWeek_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScheduleWeek] PRIMARY KEY CLUSTERED ([ScheduleId] ASC, [WeekDayId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScheduleWeek_Schedule] FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId]) ON DELETE CASCADE
);


GO


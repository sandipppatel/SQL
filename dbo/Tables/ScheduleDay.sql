CREATE TABLE [dbo].[ScheduleDay] (
    [ScheduleId] INT              NOT NULL,
    [DayId]      SMALLINT         NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_ScheduleDay_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScheduleDay] PRIMARY KEY CLUSTERED ([ScheduleId] ASC, [DayId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScheduleDay_Schedule] FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId]) ON DELETE CASCADE
);


GO


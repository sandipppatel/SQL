CREATE TABLE [dbo].[ScheduleMonth] (
    [ScheduleId] INT              NOT NULL,
    [MonthId]    SMALLINT         NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_ScheduleMonth_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScheduleMonth] PRIMARY KEY CLUSTERED ([ScheduleId] ASC, [MonthId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScheduleMonth_Schedule] FOREIGN KEY ([ScheduleId]) REFERENCES [dbo].[Schedule] ([ScheduleId]) ON DELETE CASCADE
);


GO


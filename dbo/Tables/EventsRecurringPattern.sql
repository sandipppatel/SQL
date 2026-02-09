CREATE TABLE [dbo].[EventsRecurringPattern] (
    [EventsCalendarID]      INT              NOT NULL,
    [EventsRecurringTypeID] INT              NOT NULL,
    [SeparationCount]       INT              NULL,
    [MaxNumOfOccurrences]   INT              NULL,
    [DayOfWeek]             INT              NULL,
    [WeekOfMonth]           INT              NULL,
    [DayOfMonth]            INT              NULL,
    [MonthOfYear]           INT              NULL,
    [EndDate]               DATE             NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_EventsRecurringPattern_EventsCalendar] FOREIGN KEY ([EventsCalendarID]) REFERENCES [dbo].[EventsCalendar] ([EventsCalendarID]),
    CONSTRAINT [FK_EventsRecurringPattern_EventsRecurringType] FOREIGN KEY ([EventsRecurringTypeID]) REFERENCES [dbo].[EventsRecurringType] ([EventsRecurringTypeID])
);


GO


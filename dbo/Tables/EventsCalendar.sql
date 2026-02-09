CREATE TABLE [dbo].[EventsCalendar] (
    [EventsCalendarID]       INT              IDENTITY (1, 1) NOT NULL,
    [Subject]                NVARCHAR (250)   NOT NULL,
    [Description]            NVARCHAR (500)   NOT NULL,
    [StartDate]              DATE             NOT NULL,
    [EndDate]                DATE             NULL,
    [StartTime]              TIME (7)         NULL,
    [EndTime]                TIME (7)         NULL,
    [ThemeColor]             NVARCHAR (10)    NULL,
    [IsFullDay]              BIT              NOT NULL,
    [IsRecurring]            BIT              NOT NULL,
    [CompanyID]              TINYINT          NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [ParentEventsCalendarID] INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EventsCa__331AEEA2BACF09BB] PRIMARY KEY CLUSTERED ([EventsCalendarID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EventsCalendar_EventsCalendar] FOREIGN KEY ([ParentEventsCalendarID]) REFERENCES [dbo].[EventsCalendar] ([EventsCalendarID])
);


GO


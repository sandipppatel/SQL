CREATE TABLE [dbo].[EventsInstance] (
    [EventsInstanceID] INT              IDENTITY (1, 1) NOT NULL,
    [EventsCalendarID] INT              NOT NULL,
    [IsRescheduled]    BIT              NOT NULL,
    [IsCancelled]      BIT              NOT NULL,
    [StartDate]        DATE             NULL,
    [EndDate]          DATE             NULL,
    [StartTime]        TIME (7)         NULL,
    [EndTime]          TIME (7)         NULL,
    [IsFullDayEvent]   BIT              NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [CompanyID]        TINYINT          NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventsInstance] PRIMARY KEY CLUSTERED ([EventsInstanceID] ASC) WITH (FILLFACTOR = 90)
);


GO


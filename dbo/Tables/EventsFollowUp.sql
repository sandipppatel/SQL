CREATE TABLE [dbo].[EventsFollowUp] (
    [EventsFollowUpID] INT              IDENTITY (1, 1) NOT NULL,
    [EventsCalendarID] INT              NOT NULL,
    [SelectionID]      INT              NOT NULL,
    [FollowUpTypeID]   INT              NOT NULL,
    [CompanyID]        TINYINT          NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventsFollowUp] PRIMARY KEY CLUSTERED ([EventsFollowUpID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EventsFollowUp_EventsCalendar] FOREIGN KEY ([EventsCalendarID]) REFERENCES [dbo].[EventsCalendar] ([EventsCalendarID])
);


GO


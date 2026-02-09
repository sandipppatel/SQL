CREATE TABLE [dbo].[EventsInvitation] (
    [EventsInvitationID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]             INT              NOT NULL,
    [EventsCalendarID]   INT              NOT NULL,
    [Response]           VARCHAR (50)     NULL,
    [DateSent]           DATETIME         NULL,
    [RespondDate]        DATETIME         NULL,
    [ModeSent]           VARCHAR (50)     NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [ISCallDone]         BIT              DEFAULT ((0)) NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventsInvitation] PRIMARY KEY CLUSTERED ([EventsInvitationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EventInvitations_EventsCalendar] FOREIGN KEY ([EventsCalendarID]) REFERENCES [dbo].[EventsCalendar] ([EventsCalendarID]),
    CONSTRAINT [FK_EventInvitations_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_EventsCalendarID]
    ON [dbo].[EventsInvitation]([EventsCalendarID] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_ISCallDone]
    ON [dbo].[EventsInvitation]([ISCallDone] ASC)
    INCLUDE([EventsCalendarID]) WITH (FILLFACTOR = 90);


GO


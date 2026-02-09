CREATE TABLE [dbo].[EventOutlookMeetingRequestTxn] (
    [EventOutlookMeetingRequestID] INT            IDENTITY (1, 1) NOT NULL,
    [EventsCalendarID]             INT            NULL,
    [SentTo]                       NVARCHAR (500) NULL,
    [SelectionID]                  INT            NULL,
    [SentDate]                     DATETIME       NULL,
    [ISSend]                       BIT            NULL,
    [Comment]                      NVARCHAR (MAX) NULL
);


GO


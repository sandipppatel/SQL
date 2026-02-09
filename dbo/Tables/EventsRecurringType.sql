CREATE TABLE [dbo].[EventsRecurringType] (
    [EventsRecurringTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [RecurringTypeText]     VARCHAR (50)     NOT NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EventRecurringType] PRIMARY KEY CLUSTERED ([EventsRecurringTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


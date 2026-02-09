CREATE TABLE [dbo].[LocalSettings] (
    [LocalSettingsID] INT              IDENTITY (1, 1) NOT NULL,
    [TimeZone]        INT              NOT NULL,
    [DateFormat]      VARCHAR (50)     NOT NULL,
    [TimeFormat]      VARCHAR (50)     NOT NULL,
    [WeekDay]         INT              NOT NULL,
    [Calender]        INT              NOT NULL,
    [Language]        INT              NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [CreatedDate]     DATETIME         NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [UserID]          INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_LocalSettings] PRIMARY KEY CLUSTERED ([LocalSettingsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_LocalSettings_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


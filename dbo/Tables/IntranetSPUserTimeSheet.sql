CREATE TABLE [dbo].[IntranetSPUserTimeSheet] (
    [ID]              INT              IDENTITY (1, 1) NOT NULL,
    [ProjectTitle]    VARCHAR (250)    NULL,
    [TotalHours]      VARCHAR (10)     NULL,
    [DisplayUserName] VARCHAR (250)    NULL,
    [UserID]          INT              NULL,
    [ProjectID]       INT              NULL,
    [ClientName]      VARCHAR (250)    NULL,
    [SubClientName]   VARCHAR (250)    NULL,
    [Email]           VARCHAR (250)    NULL,
    [StartDate]       DATETIME         NULL,
    [EndDate]         DATETIME         NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO


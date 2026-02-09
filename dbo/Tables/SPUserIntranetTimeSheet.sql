CREATE TABLE [dbo].[SPUserIntranetTimeSheet] (
    [ID]              INT              IDENTITY (1, 1) NOT NULL,
    [ProjectTitle]    VARCHAR (250)    NULL,
    [TotalHours]      VARCHAR (10)     NULL,
    [DisplayUserName] VARCHAR (250)    NULL,
    [ClientID]        INT              NULL,
    [Email]           VARCHAR (250)    NULL,
    [StartDate]       DATETIME         NULL,
    [EndDate]         DATETIME         NULL,
    [CompanyName]     VARCHAR (10)     NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO


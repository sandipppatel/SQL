CREATE TABLE [dbo].[PortalIDbyNameString] (
    [PortalIDbyNameStringID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailSubject]           VARCHAR (500)    NULL,
    [EmailBody]              VARCHAR (MAX)    NULL,
    [FromEmail]              VARCHAR (500)    NULL,
    [CompanyID]              INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PortalIDbyNameStringID] ASC) WITH (FILLFACTOR = 85)
);


GO


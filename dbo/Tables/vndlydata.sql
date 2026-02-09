CREATE TABLE [dbo].[vndlydata] (
    [EmailReceiveFromSvcID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailTo]               VARCHAR (MAX)    NOT NULL,
    [EmailFrom]             VARCHAR (255)    NOT NULL,
    [EmailSubject]          VARCHAR (MAX)    NULL,
    [EmailBody]             VARCHAR (MAX)    NULL,
    [BodyType]              BIT              NOT NULL,
    [EmailActualDate]       DATETIME         NOT NULL,
    [EmailReceiveDate]      DATETIME         NULL,
    [EmailFolderID]         INT              NULL,
    [CompanyID]             INT              NOT NULL,
    [FromEmailID]           INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO


CREATE TABLE [dbo].[COVID19PagesMaster] (
    [PageID]       INT              IDENTITY (1, 1) NOT NULL,
    [PageTitle]    VARCHAR (250)    NULL,
    [PageContent]  VARCHAR (MAX)    NULL,
    [PageStatus]   INT              NULL,
    [CreatedBy]    INT              NULL,
    [CreatedDate]  DATETIME         NULL,
    [ModifiedBy]   INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_COVID19PagesMaster] PRIMARY KEY CLUSTERED ([PageID] ASC) WITH (FILLFACTOR = 90)
);


GO


CREATE TABLE [dbo].[COVID19Subscribe] (
    [CovidSubscribeID] INT              IDENTITY (1, 1) NOT NULL,
    [FullName]         VARCHAR (350)    NULL,
    [Email]            VARCHAR (350)    NULL,
    [SubscribeStatus]  INT              NULL,
    [CreatedDate]      DATETIME         NULL,
    [ModifiedDate]     DATETIME         NULL,
    [IPAddress]        VARCHAR (350)    NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_COVID19Subscribe] PRIMARY KEY CLUSTERED ([CovidSubscribeID] ASC) WITH (FILLFACTOR = 90)
);


GO


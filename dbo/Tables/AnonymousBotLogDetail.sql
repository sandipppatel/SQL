CREATE TABLE [dbo].[AnonymousBotLogDetail] (
    [AnonymousBotLogDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [JSSessionCode]           VARCHAR (50)     NULL,
    [ClickDateTime]           DATETIME         DEFAULT (getdate()) NULL,
    [CloseDateTime]           TIME (7)         NULL,
    [IPAddress]               VARCHAR (50)     NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AnonymousBotLogDetail] PRIMARY KEY CLUSTERED ([AnonymousBotLogDetailID] ASC) WITH (FILLFACTOR = 90)
);


GO


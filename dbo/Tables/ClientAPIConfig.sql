CREATE TABLE [dbo].[ClientAPIConfig] (
    [ClientAPIConfigID] INT              NOT NULL,
    [ClientID]          INT              IDENTITY (1, 1) NOT NULL,
    [AuthenticationKey] VARCHAR (500)    NULL,
    [APICallCount]      INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF__ClientAPI__Creat__2CA6F610] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK_ClientAPIConfig] PRIMARY KEY CLUSTERED ([ClientAPIConfigID] ASC) WITH (FILLFACTOR = 90)
);


GO


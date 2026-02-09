CREATE TABLE [dbo].[ApiTransactionLog] (
    [LogId]                  INT            IDENTITY (1, 1) NOT NULL,
    [UserId]                 INT            NOT NULL,
    [ApiUrl]                 NVARCHAR (500) NOT NULL,
    [RequestContent]         NVARCHAR (MAX) NULL,
    [ResponseContent]        NVARCHAR (MAX) NULL,
    [RequestTimestamp]       DATETIME       DEFAULT (getdate()) NOT NULL,
    [ResponseTimestamp]      DATETIME       DEFAULT (getdate()) NOT NULL,
    [TimespanInMilliseconds] BIGINT         NULL,
    [StatusCode]             INT            NULL,
    [ErrorMessage]           NVARCHAR (MAX) NULL,
    [EmailReceiveFromSvcID]  INT            NULL,
    PRIMARY KEY CLUSTERED ([LogId] ASC) WITH (FILLFACTOR = 90)
);


GO


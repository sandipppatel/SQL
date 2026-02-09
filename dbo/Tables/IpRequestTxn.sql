CREATE TABLE [dbo].[IpRequestTxn] (
    [IpRequestTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [IpAddress]         NVARCHAR (50)    NOT NULL,
    [RequestedDateTime] DATETIME         NOT NULL,
    [CallMethod]        NVARCHAR (500)   NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IpRequestTxn] PRIMARY KEY CLUSTERED ([IpRequestTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO


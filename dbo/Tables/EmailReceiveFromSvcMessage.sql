CREATE TABLE [dbo].[EmailReceiveFromSvcMessage] (
    [EmailReceiveFromSvcMessageID] INT            IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID]        INT            NOT NULL,
    [InternalExchangeMessageID]    VARCHAR (1000) NOT NULL,
    [CreatedOn]                    DATETIME       NOT NULL,
    CONSTRAINT [PK_EmailReceiveFromSvcMessage] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcMessageID] ASC) WITH (FILLFACTOR = 90)
);


GO


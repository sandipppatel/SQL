CREATE TABLE [dbo].[CryptoLogsTxn] (
    [CryptoLogsTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [Message]         NVARCHAR (MAX)   NOT NULL,
    [InnerMessage]    NVARCHAR (MAX)   NULL,
    [StackTrace]      NVARCHAR (MAX)   NULL,
    [Method]          NVARCHAR (MAX)   NOT NULL,
    [Data]            NVARCHAR (MAX)   NULL,
    [CreatedDate]     DATETIME         CONSTRAINT [DF_CryptoLogsTxn_CreatedDate] DEFAULT (getutcdate()) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CryptoLogsTxn] PRIMARY KEY CLUSTERED ([CryptoLogsTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO


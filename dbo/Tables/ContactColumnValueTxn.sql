CREATE TABLE [dbo].[ContactColumnValueTxn] (
    [ContactColumnValueID] INT              IDENTITY (1, 1) NOT NULL,
    [ContactID]            INT              NOT NULL,
    [ContactColumnID]      INT              NOT NULL,
    [ColumnValue]          VARCHAR (500)    NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [ModifiedDate]         DATETIME         NULL,
    [ModifiedBy]           INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactColumnValueTxn] PRIMARY KEY CLUSTERED ([ContactColumnValueID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ContactColumnValueTxn_ContactColumnTxn] FOREIGN KEY ([ContactColumnID]) REFERENCES [dbo].[ContactColumnTxn] ([ContactColumnID]),
    CONSTRAINT [FK_ContactColumnValueTxn_ContactMaster] FOREIGN KEY ([ContactID]) REFERENCES [dbo].[ContactMaster] ([ContactID])
);


GO


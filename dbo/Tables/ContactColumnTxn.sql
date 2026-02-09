CREATE TABLE [dbo].[ContactColumnTxn] (
    [ContactColumnID] INT              IDENTITY (1, 1) NOT NULL,
    [ContactListID]   INT              NOT NULL,
    [ColumnField]     VARCHAR (100)    NULL,
    [ColumnName]      VARCHAR (100)    NOT NULL,
    [CreatedDate]     DATETIME         NOT NULL,
    [CreatedBy]       INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactColumnTxn] PRIMARY KEY CLUSTERED ([ContactColumnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ContactColumnTxn_ContactListMaster] FOREIGN KEY ([ContactListID]) REFERENCES [dbo].[ContactListMaster] ([ContactListID])
);


GO


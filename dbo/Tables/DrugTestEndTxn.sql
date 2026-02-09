CREATE TABLE [dbo].[DrugTestEndTxn] (
    [DrugTestEndTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DrugTestID]       INT              NOT NULL,
    [EndDate]          DATETIME         NOT NULL,
    [CreatedBy]        INT              NOT NULL,
    [CreatedDate]      DATETIME         CONSTRAINT [DF_DrugTestEndTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]       INT              NULL,
    [ModifiedDate]     DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DrugTestEndTxn] PRIMARY KEY CLUSTERED ([DrugTestEndTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_DrugTestEndTxn_DrugTest] FOREIGN KEY ([DrugTestID]) REFERENCES [dbo].[DrugTest] ([DrugTestID])
);


GO


CREATE TABLE [dbo].[DrugTestStartTxn] (
    [DrugTestStartTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DrugTestID]         INT              NOT NULL,
    [StartDate]          DATETIME         NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_DrugTestStartTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DrugTestStartTxn] PRIMARY KEY CLUSTERED ([DrugTestStartTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_DrugTestStartTxn_DrugTest] FOREIGN KEY ([DrugTestID]) REFERENCES [dbo].[DrugTest] ([DrugTestID])
);


GO


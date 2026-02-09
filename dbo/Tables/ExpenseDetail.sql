CREATE TABLE [dbo].[ExpenseDetail] (
    [ExpenseDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseTypeID]   INT              NULL,
    [ExpenseMasterID] INT              NULL,
    [ExpenseDateFrom] DATE             NULL,
    [ExpenseDateTo]   DATE             NULL,
    [ExpenseDetails]  VARCHAR (500)    NULL,
    [Comment]         VARCHAR (500)    NULL,
    [Amount]          DECIMAL (8, 2)   NULL,
    [IsActive]        BIT              NULL,
    [CurrencyID]      INT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseDetail] PRIMARY KEY CLUSTERED ([ExpenseDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ExpenseDetail.ExpenseMasterID_to_ExpenseMaster.ExpenseMasterID] FOREIGN KEY ([ExpenseMasterID]) REFERENCES [dbo].[ExpenseMaster] ([ExpenseMasterID]),
    CONSTRAINT [ExpenseDetail.ExpenseTypeID_to_ExpenseTypeMaster.ExpensetypeID] FOREIGN KEY ([ExpenseTypeID]) REFERENCES [dbo].[ExpenseTypeMaster] ([ExpenseTypeID]),
    CONSTRAINT [FK_ExpenseDetail_ExpenseDetail] FOREIGN KEY ([CurrencyID]) REFERENCES [dbo].[CurrencyMaster] ([CurrencyID])
);


GO


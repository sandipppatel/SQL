CREATE TYPE [dbo].[TT_SC_TimeSheetExpense] AS TABLE (
    [ExpenseDetailID]         INT            NOT NULL,
    [ExpenseTypeID]           INT            NULL,
    [ExpenseDateFrom]         DATE           NULL,
    [ExpenseDateTo]           DATE           NULL,
    [Comment]                 VARCHAR (500)  NULL,
    [Amount]                  DECIMAL (8, 2) NULL,
    [CurrencyID]              INT            NOT NULL,
    [AttachementID]           INT            NOT NULL,
    [AttachmentFileName]      VARCHAR (250)  NULL,
    [AttachmentFileType]      VARCHAR (250)  NULL,
    [AttachmentFileExtension] VARCHAR (50)   NULL,
    [AttachmentFileContent]   VARCHAR (MAX)  NULL);


GO


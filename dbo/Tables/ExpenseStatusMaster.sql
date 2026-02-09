CREATE TABLE [dbo].[ExpenseStatusMaster] (
    [ExpenseStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseStatusName] VARCHAR (50)     NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseStatusMaster] PRIMARY KEY CLUSTERED ([ExpenseStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


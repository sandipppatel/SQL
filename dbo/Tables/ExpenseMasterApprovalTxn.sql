CREATE TABLE [dbo].[ExpenseMasterApprovalTxn] (
    [ExpenseMasterApprovalID] INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseMasterID]         INT              NULL,
    [ExpenseDetailID]         INT              NULL,
    [ApprovedBy]              INT              NULL,
    [ApprovedDate]            DATETIME         NULL,
    [ApprovedAmount]          DECIMAL (8, 2)   NULL,
    [StatusID]                INT              NULL,
    [Comments]                VARCHAR (1000)   NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseMasterApprovalID] PRIMARY KEY CLUSTERED ([ExpenseMasterApprovalID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ExpenseMasterApprovalTxn.ExpenseDetailID_To_ExpenseDetail.ExpenseDetailID] FOREIGN KEY ([ExpenseMasterApprovalID]) REFERENCES [dbo].[ExpenseMasterApprovalTxn] ([ExpenseMasterApprovalID]),
    CONSTRAINT [ExpenseMasterApprovalTxn.ExpenseMasterID_to_ExpenseMaster.ExpenseMasterID] FOREIGN KEY ([ExpenseMasterID]) REFERENCES [dbo].[ExpenseMaster] ([ExpenseMasterID]),
    CONSTRAINT [ExpenseStatusmaster.ExpenseStatusID_to_ExpenseMasterApprovalTxn.StatusID] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[ExpenseStatusMaster] ([ExpenseStatusID]),
    CONSTRAINT [usermaster.userID_to_ExpenseMasterApproval.ApprovedBy] FOREIGN KEY ([ApprovedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


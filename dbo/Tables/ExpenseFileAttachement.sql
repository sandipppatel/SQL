CREATE TABLE [dbo].[ExpenseFileAttachement] (
    [AttachementID]           INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseDetailID]         INT              NULL,
    [AttachmentFileName]      VARCHAR (250)    NULL,
    [AttachmentFileType]      VARCHAR (250)    NULL,
    [AttachmentFileExtension] VARCHAR (50)     NULL,
    [IsActive]                BIT              NULL,
    [AttachmentFileContent]   VARBINARY (MAX)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseFileAttachement] PRIMARY KEY CLUSTERED ([AttachementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ExpenseFileAttachement_ExpenseDetailID_to_ExpenseMasterApproval_ExpenseDetailID] FOREIGN KEY ([ExpenseDetailID]) REFERENCES [dbo].[ExpenseDetail] ([ExpenseDetailID])
);


GO


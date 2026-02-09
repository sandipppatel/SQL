CREATE TABLE [dbo].[ExpenseTypeAllowance] (
    [ExpenseTypeAllowanceID] INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseTypeID]          INT              NULL,
    [MaxCompanyAllow]        INT              NULL,
    [AllowanceType]          VARCHAR (25)     NULL,
    [ClientID]               INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseTypeAllowance] PRIMARY KEY CLUSTERED ([ExpenseTypeAllowanceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [ExpenseTypeAllowance.ClientID_to_ClientMaster.ClientID] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO


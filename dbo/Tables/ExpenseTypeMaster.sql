CREATE TABLE [dbo].[ExpenseTypeMaster] (
    [ExpenseTypeID]  INT              IDENTITY (1, 1) NOT NULL,
    [ExpenseDetails] VARCHAR (250)    NULL,
    [Comments]       VARCHAR (500)    NULL,
    [CreatedBy]      INT              NOT NULL,
    [CreatedDate]    DATETIME         NULL,
    [ModifiedBy]     INT              NOT NULL,
    [ModifiedDate]   DATETIME         NULL,
    [IsActive]       BIT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExpenseTypeMaster] PRIMARY KEY CLUSTERED ([ExpenseTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [UserMaster_userID_to_ExpenseTypeMaster_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [UserMaster_userID_to_ExpenseTypeMaster_ModifyedBy] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


CREATE TABLE [dbo].[TimesheetDelegateUserTxn] (
    [TimesheetDelegateUserTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                     INT              NOT NULL,
    [DelegateUserID]             INT              NOT NULL,
    [IsDelegateAssign]           INT              NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_TimesheetDelegateUserTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CompanyID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TimesheetDelegateUserTxn] PRIMARY KEY CLUSTERED ([TimesheetDelegateUserTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO


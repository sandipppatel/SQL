CREATE TABLE [dbo].[DelegateUserDateTxn] (
    [DelegateUserDateTxnID]      INT              IDENTITY (1, 1) NOT NULL,
    [TimesheetDelegateUserTxnID] INT              NOT NULL,
    [StartDate]                  DATETIME         NULL,
    [EndDate]                    DATETIME         NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_DelegateUserDateTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CompanyID]                  INT              NULL,
    [ISActive]                   BIT              CONSTRAINT [DF_DelegateUserDateTxn_ISActive] DEFAULT ((0)) NOT NULL,
    [DelegateUserID]             INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DelegateUserDateTxn] PRIMARY KEY CLUSTERED ([DelegateUserDateTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO


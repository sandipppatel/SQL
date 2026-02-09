CREATE TABLE [dbo].[TransactionTypeMaster] (
    [TransactionTypeID]   TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TransactionTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_TransactionTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TransactionTypeMaster] PRIMARY KEY CLUSTERED ([TransactionTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO


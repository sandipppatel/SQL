CREATE TABLE [dbo].[GovtAgencyCategoryTxn] (
    [GovtAgencyCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [GovtAgencyCategoryID]    INT              NOT NULL,
    [CompanyID]               INT              NULL,
    [Comment]                 NVARCHAR (300)   NULL,
    [CreatedBy]               INT              NULL,
    [CreatedDate]             DATETIME         NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GovtAgencyCategoryTxn] PRIMARY KEY CLUSTERED ([GovtAgencyCategoryTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_GovtAgencyCategoryTxn_GovtAgencyCategoryMaster] FOREIGN KEY ([GovtAgencyCategoryID]) REFERENCES [dbo].[GovtAgencyCategoryMaster] ([GovtAgencyCategoryID])
);


GO


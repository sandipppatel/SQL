CREATE TABLE [dbo].[ClientAddressTxn] (
    [ClientAddressTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]           INT              NOT NULL,
    [AddressID]          INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ClientAddressTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientAddressTxn] PRIMARY KEY CLUSTERED ([ClientAddressTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientAddressTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO


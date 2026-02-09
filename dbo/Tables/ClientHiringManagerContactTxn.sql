CREATE TABLE [dbo].[ClientHiringManagerContactTxn] (
    [ClientHiringManagerContactTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientHiringManagerID]           INT              NOT NULL,
    [AddressID]                       INT              NOT NULL,
    [CompanyID]                       TINYINT          CONSTRAINT [DF_ClientHiringManagerContactTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientHiringManagerContactTxn] PRIMARY KEY CLUSTERED ([ClientHiringManagerContactTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientHiringManagerContactTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_ClientHiringManagerContactTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID])
);


GO


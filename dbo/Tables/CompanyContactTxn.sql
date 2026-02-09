CREATE TABLE [dbo].[CompanyContactTxn] (
    [CompanyContactTxnID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [AddressID]             INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CompanyContactTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ContactPersonName]     VARCHAR (50)     NOT NULL,
    [OfficeNumber]          VARCHAR (15)     NULL,
    [Fax]                   VARCHAR (15)     NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [IsActive]              BIT              DEFAULT ((1)) NOT NULL,
    [Email]                 VARCHAR (250)    NULL,
    [Title]                 VARCHAR (250)    NULL,
    [PositionGroupMasterID] INT              NULL,
    CONSTRAINT [PK_CompanyContactTxn] PRIMARY KEY CLUSTERED ([CompanyContactTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CompanyContactTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID])
);


GO


CREATE TABLE [dbo].[VendorAliasName] (
    [VendorAliasID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VendorAliasText] VARCHAR (100)    NOT NULL,
    [VendorID]        INT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_VendorAliasName_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorAliasName] PRIMARY KEY CLUSTERED ([VendorAliasID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorAliasName_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO


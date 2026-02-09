CREATE TABLE [dbo].[VendorAsSubContractor] (
    [VendorAsSubContractorID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                INT              NOT NULL,
    [VendorID]                INT              NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_VendorAsSubContractor_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorAsSubContractor] PRIMARY KEY CLUSTERED ([VendorAsSubContractorID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorAsSubContractor_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_VendorAsSubContractor_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO


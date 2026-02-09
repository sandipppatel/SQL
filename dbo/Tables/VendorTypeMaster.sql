CREATE TABLE [dbo].[VendorTypeMaster] (
    [VendorTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VendorTypeText] VARCHAR (25)     NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_VendorTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([VendorTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


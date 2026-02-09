CREATE TABLE [dbo].[VendorWebsite] (
    [VendorWebsiteID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VendorWebsiteText] VARCHAR (255)    NOT NULL,
    [VendorID]          INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_VendorWebsite_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VendorWebsite] PRIMARY KEY CLUSTERED ([VendorWebsiteID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorWebsite_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO


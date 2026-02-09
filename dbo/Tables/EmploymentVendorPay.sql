CREATE TABLE [dbo].[EmploymentVendorPay] (
    [EmploymentVendorPayID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]     INT              NOT NULL,
    [VendorID]              INT              NOT NULL,
    [VendorPay]             NUMERIC (18, 2)  NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmploymentVendorPay_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentVendorPay] PRIMARY KEY CLUSTERED ([EmploymentVendorPayID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentVendorPay_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_EmploymentVendorPay_VendorMaster] FOREIGN KEY ([VendorID]) REFERENCES [dbo].[VendorMaster] ([VendorID])
);


GO


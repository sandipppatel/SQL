CREATE TABLE [dbo].[VendorMailManage] (
    [VendorMailManageID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientContactTxnID] INT              NOT NULL,
    [EmployeeID]         INT              NULL,
    [VendorMailSentID]   INT              NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_VendorMailManage_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_endorMailManage] PRIMARY KEY CLUSTERED ([VendorMailManageID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VendorMailManage_ClientContactTxn] FOREIGN KEY ([ClientContactTxnID]) REFERENCES [dbo].[ClientContactTxn] ([ClientContactTxnID]),
    CONSTRAINT [FK_VendorMailManage_Employment] FOREIGN KEY ([EmployeeID]) REFERENCES [dbo].[Employment] ([EmploymentID]),
    CONSTRAINT [FK_VendorMailManage_VendorMailSent] FOREIGN KEY ([VendorMailSentID]) REFERENCES [dbo].[VendorMailSent] ([VendorMailSentID])
);


GO


CREATE TABLE [dbo].[AdjustmentMaster] (
    [AdjustmentMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InvoiceDetailID]    INT              NOT NULL,
    [EmploymentMasterID] INT              NOT NULL,
    [QBTPayRollTypeID]   INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_AdjustmentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AdjustmentMaster] PRIMARY KEY CLUSTERED ([AdjustmentMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AdjustmentMaster_EmploymentMaster] FOREIGN KEY ([EmploymentMasterID]) REFERENCES [dbo].[EmploymentMaster] ([EmploymentMasterID]),
    CONSTRAINT [FK_AdjustmentMaster_InvoiceDetail] FOREIGN KEY ([InvoiceDetailID]) REFERENCES [dbo].[InvoiceDetail] ([InvoiceDetailID]),
    CONSTRAINT [FK_AdjustmentMaster_QBTPayRollTypeMaster] FOREIGN KEY ([QBTPayRollTypeID]) REFERENCES [dbo].[QBTPayRollTypeMaster] ([QBTPayRollTypeID])
);


GO


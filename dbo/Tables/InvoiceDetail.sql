CREATE TABLE [dbo].[InvoiceDetail] (
    [InvoiceDetailID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InvoiceMasterID]          INT              NOT NULL,
    [ServicedDate]             DATETIME         NULL,
    [Quantity]                 DECIMAL (8, 2)   NULL,
    [ItemDescription]          VARCHAR (250)    NULL,
    [RatePerUnit]              DECIMAL (8, 2)   NULL,
    [Amount]                   DECIMAL (8, 2)   NOT NULL,
    [QBTimesheetWorkedHoursID] VARCHAR (2000)   NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_InvoiceDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceDetail] PRIMARY KEY CLUSTERED ([InvoiceDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InvoiceDetail_InvoiceMaster] FOREIGN KEY ([InvoiceMasterID]) REFERENCES [dbo].[InvoiceMaster] ([InvoiceMasterID])
);


GO

CREATE NONCLUSTERED INDEX [IX_InvoiceDetail_InvoiceMasterID]
    ON [dbo].[InvoiceDetail]([InvoiceMasterID] ASC) WITH (FILLFACTOR = 90);


GO


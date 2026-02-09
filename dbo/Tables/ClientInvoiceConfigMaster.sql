CREATE TABLE [dbo].[ClientInvoiceConfigMaster] (
    [ClientInvoiceConfigMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                    INT              NOT NULL,
    [InvoiceTermID]               INT              NOT NULL,
    [TermsDays]                   INT              NULL,
    [InvoiceDiscountID]           INT              NOT NULL,
    [DiscountPercentage]          DECIMAL (18, 2)  NULL,
    [CreatedBy]                   INT              NOT NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_ClientInvoiceConfigMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_ClientInvoiceConfigMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsPreApplied]                BIT              CONSTRAINT [DF_ClientInvoiceConfigMaster_IsPreApplied] DEFAULT ((0)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientInvoiceConfigMaster] PRIMARY KEY CLUSTERED ([ClientInvoiceConfigMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientInvoiceConfigMaster_FinanceClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[FinanceClientMaster] ([FinanceClientID])
);


GO


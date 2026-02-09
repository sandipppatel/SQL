CREATE TABLE [dbo].[InvoiceMaster] (
    [InvoiceMasterID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InvoiceNo]           VARCHAR (20)     NOT NULL,
    [InvoiceDate]         DATETIME         NOT NULL,
    [PONo]                VARCHAR (20)     NULL,
    [ClientID]            INT              NOT NULL,
    [AddressID]           INT              NULL,
    [CustomerMessage]     VARCHAR (1000)   NULL,
    [Memo]                VARCHAR (500)    NULL,
    [TotalNetAmount]      DECIMAL (8, 2)   NOT NULL,
    [PaymetApplied]       DECIMAL (8, 2)   NOT NULL,
    [BalanceDue]          DECIMAL (8, 2)   NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_InvoiceMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [Terms]               INT              NULL,
    [DiscountAmt]         DECIMAL (8, 2)   CONSTRAINT [DF__InvoiceMa__Disco__518BA092] DEFAULT ((0)) NULL,
    [DueDate]             DATETIME         NULL,
    [DiscountPercentage]  DECIMAL (18, 2)  NULL,
    [DiscountType]        INT              NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InvoiceMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InvoiceModuleTypeID] INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceMaster] PRIMARY KEY CLUSTERED ([InvoiceMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InvoiceMaster_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_InvoiceMaster_FinanceClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[FinanceClientMaster] ([FinanceClientID]),
    CONSTRAINT [FK_InvoiceMaster_InvoiceModuleType] FOREIGN KEY ([InvoiceModuleTypeID]) REFERENCES [dbo].[InvoiceModuleType] ([InvoiceModuleTypeID])
);


GO


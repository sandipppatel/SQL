CREATE TABLE [dbo].[InvoiceMaster_Backup03102019] (
    [InvoiceMasterID]     INT              IDENTITY (1, 1) NOT NULL,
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
    [CreatedDate]         DATETIME         NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [Terms]               INT              NULL,
    [DiscountAmt]         DECIMAL (8, 2)   NULL,
    [DueDate]             DATETIME         NULL,
    [DiscountPercentage]  DECIMAL (18, 2)  NULL,
    [DiscountType]        INT              NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [InvoiceModuleTypeID] INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO


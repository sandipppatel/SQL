CREATE TABLE [dbo].[FinanceClientMaster] (
    [FinanceClientID]     INT              IDENTITY (1, 1) NOT NULL,
    [ClientName]          VARCHAR (100)    NOT NULL,
    [IsActive]            BIT              CONSTRAINT [DF_FinanceClientMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [Weekend]             VARCHAR (15)     NULL,
    [ShortName]           VARCHAR (15)     NULL,
    [ClientPortalID]      INT              NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_FinanceClientMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_FinanceClientMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InvoiceTypeID]       TINYINT          NULL,
    [OTMultiplier]        NUMERIC (18, 2)  NULL,
    [PayrateOTMultiplier] NUMERIC (18, 2)  NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FinanceClientMaster] PRIMARY KEY CLUSTERED ([FinanceClientID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_FinanceClientMaster_InvoiceTypeMater] FOREIGN KEY ([InvoiceTypeID]) REFERENCES [dbo].[InvoiceTypeMater] ([InvoiceTypeID])
);


GO


CREATE TABLE [dbo].[ClientDiscount] (
    [ClientDiscountID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DiscountTypeID]     INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [DiscountPercentage] DECIMAL (18, 4)  NOT NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_ClientDiscount_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientDiscount] PRIMARY KEY CLUSTERED ([ClientDiscountID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientDiscount_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientDiscount_DiscountTypeMaster] FOREIGN KEY ([DiscountTypeID]) REFERENCES [dbo].[DiscountTypeMaster] ([DiscountTypeID])
);


GO


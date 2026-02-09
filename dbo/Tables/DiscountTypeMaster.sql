CREATE TABLE [dbo].[DiscountTypeMaster] (
    [DiscountTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DiscountTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_DiscountTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DiscountTypeMaster] PRIMARY KEY CLUSTERED ([DiscountTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


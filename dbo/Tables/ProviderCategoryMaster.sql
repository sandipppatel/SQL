CREATE TABLE [dbo].[ProviderCategoryMaster] (
    [ProviderCategoryID]   INT              IDENTITY (1, 1) NOT NULL,
    [ProviderCategoryText] VARCHAR (100)    NOT NULL,
    [CompanyID]            INT              NULL,
    [IsActive]             BIT              CONSTRAINT [DF_ProviderCategoryMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]          DATETIME         NULL,
    [CreatedBy]            INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [ModifiedBy]           INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ProviderCategoryMaster] PRIMARY KEY CLUSTERED ([ProviderCategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


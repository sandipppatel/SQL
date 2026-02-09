CREATE TABLE [dbo].[AlternatePointOfContact] (
    [AlternatePointOfContactID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContactName]               VARCHAR (100)    NOT NULL,
    [ContactNumber]             VARCHAR (20)     NOT NULL,
    [Email]                     VARCHAR (255)    NULL,
    [RelationshipOfContact]     VARCHAR (50)     NULL,
    [BackgroundAndDrugCheckID]  INT              NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_AlternatePointOfContact_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AlternatePointOfContact] PRIMARY KEY CLUSTERED ([AlternatePointOfContactID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AlternatePointOfContact_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO


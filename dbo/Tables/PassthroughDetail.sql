CREATE TABLE [dbo].[PassthroughDetail] (
    [PassthroughDetailID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BackgroundAndDrugCheckID] INT              NOT NULL,
    [PassthroughDetails]       VARCHAR (1000)   NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_PassthroughDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PassthroughDetail] PRIMARY KEY CLUSTERED ([PassthroughDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_PassthroughDetail_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO


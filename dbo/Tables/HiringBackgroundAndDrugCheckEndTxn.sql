CREATE TABLE [dbo].[HiringBackgroundAndDrugCheckEndTxn] (
    [HiringBackgroundAndDrugCheckEndTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [BackgroundAndDrugCheckID]             INT              NOT NULL,
    [EndDate]                              DATETIME         NOT NULL,
    [CreatedBy]                            INT              NOT NULL,
    [CreatedDate]                          DATETIME         CONSTRAINT [DF_HiringBackgroundAndDrugCheckEndTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                           INT              NULL,
    [ModifiedDate]                         DATETIME         NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiringBackgroundAndDrugCheckEndTxn] PRIMARY KEY CLUSTERED ([HiringBackgroundAndDrugCheckEndTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_HiringBackgroundAndDrugCheckEndTxn_BackgroundAndDrugCheckID] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO


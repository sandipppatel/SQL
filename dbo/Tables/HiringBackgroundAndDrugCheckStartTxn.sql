CREATE TABLE [dbo].[HiringBackgroundAndDrugCheckStartTxn] (
    [HiringBackgroundAndDrugCheckStartTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [BackgroundAndDrugCheckID]               INT              NOT NULL,
    [StartDate]                              DATETIME         NOT NULL,
    [CreatedBy]                              INT              NOT NULL,
    [CreatedDate]                            DATETIME         CONSTRAINT [DF_HiringBackgroundAndDrugCheckStartTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                             INT              NULL,
    [ModifiedDate]                           DATETIME         NULL,
    [LinkID]                                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HiringBackgroundAndDrugCheckStartTxn] PRIMARY KEY CLUSTERED ([HiringBackgroundAndDrugCheckStartTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_HiringBackgroundAndDrugCheckStartTxn_BackgroundAndDrugCheckID] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO


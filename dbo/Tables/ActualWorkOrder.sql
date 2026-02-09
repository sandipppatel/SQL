CREATE TABLE [dbo].[ActualWorkOrder] (
    [ActualWorkOrderID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ActualWorkOrderText]      VARCHAR (MAX)    NULL,
    [BackgroundAndDrugcheckID] INT              NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_ActualWorkOrder_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ActualWorkOrder] PRIMARY KEY CLUSTERED ([ActualWorkOrderID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ActualWorkOrder_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugcheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO


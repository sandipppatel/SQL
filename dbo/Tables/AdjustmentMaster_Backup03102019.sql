CREATE TABLE [dbo].[AdjustmentMaster_Backup03102019] (
    [AdjustmentMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [InvoiceDetailID]    INT              NOT NULL,
    [EmploymentMasterID] INT              NOT NULL,
    [QBTPayRollTypeID]   INT              NOT NULL,
    [CompanyID]          TINYINT          NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO


CREATE TABLE [dbo].[InvoiceDetail_BackupJun2018] (
    [InvoiceDetailID]          INT              IDENTITY (1, 1) NOT NULL,
    [InvoiceMasterID]          INT              NOT NULL,
    [ServicedDate]             DATETIME         NULL,
    [Quantity]                 DECIMAL (8, 2)   NULL,
    [ItemDescription]          VARCHAR (250)    NULL,
    [RatePerUnit]              DECIMAL (8, 2)   NULL,
    [Amount]                   DECIMAL (8, 2)   NOT NULL,
    [QBTimesheetWorkedHoursID] VARCHAR (200)    NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO


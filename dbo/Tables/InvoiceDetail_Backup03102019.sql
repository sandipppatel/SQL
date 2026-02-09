CREATE TABLE [dbo].[InvoiceDetail_Backup03102019] (
    [InvoiceDetailID]          INT              IDENTITY (1, 1) NOT NULL,
    [InvoiceMasterID]          INT              NOT NULL,
    [ServicedDate]             DATETIME         NULL,
    [Quantity]                 DECIMAL (8, 2)   NULL,
    [ItemDescription]          VARCHAR (250)    NULL,
    [RatePerUnit]              DECIMAL (8, 2)   NULL,
    [Amount]                   DECIMAL (8, 2)   NOT NULL,
    [QBTimesheetWorkedHoursID] VARCHAR (2000)   NULL,
    [CompanyID]                TINYINT          NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO


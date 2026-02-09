CREATE TYPE [dbo].[InvoiceDetailType] AS TABLE (
    [ServicedDate]             DATETIME       NULL,
    [Quantity]                 DECIMAL (8, 2) NULL,
    [ItemDescription]          VARCHAR (250)  NULL,
    [RatePerUnit]              DECIMAL (8, 2) NULL,
    [Amount]                   DECIMAL (8, 2) NOT NULL,
    [QBTimesheetWorkedHoursID] VARCHAR (250)  NULL,
    [EmploymentMasterID]       INT            NULL,
    [QBTPayRollTypeID]         INT            NULL,
    [InvoiceDetailID]          INT            NULL);


GO


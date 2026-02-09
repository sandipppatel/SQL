CREATE TABLE [dbo].[EmploymentExtensionDetails] (
    [EmploymentExtensionID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATxnID]     INT              NULL,
    [ExtensionReceivedDate] DATETIME         NULL,
    [ExtensionStartDate]    DATETIME         NULL,
    [ExtensionEndDate]      DATETIME         NULL,
    [NewBillRate]           NUMERIC (9, 2)   NULL,
    [NewBillRateTypeID]     INT              NULL,
    [NewPayRate]            NUMERIC (9, 2)   NULL,
    [NewPayRateTypeID]      INT              NULL,
    [HikePercentage]        NUMERIC (5, 2)   NULL,
    [Notes]                 VARCHAR (MAX)    NULL,
    [CreatedOrModifiedBy]   INT              NULL,
    [CreatedOrModifiedDate] DATETIME         NULL,
    [CompanyID]             INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ExtensionDetails] PRIMARY KEY CLUSTERED ([EmploymentExtensionID] ASC) WITH (FILLFACTOR = 90)
);


GO


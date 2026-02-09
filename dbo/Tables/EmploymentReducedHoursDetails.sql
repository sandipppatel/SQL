CREATE TABLE [dbo].[EmploymentReducedHoursDetails] (
    [EmployeeReducedHoursDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATxnID]             INT              NULL,
    [ReducedHours]                  DECIMAL (18, 2)  NULL,
    [ReducedHoursStartDate]         DATETIME         NULL,
    [ReducedHoursEndDate]           DATETIME         NULL,
    [CreatedOrModifiedBy]           INT              NULL,
    [CreatedOrModifiedDate]         DATETIME         NULL,
    [CompanyID]                     TINYINT          NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentReducedHoursDetails] PRIMARY KEY CLUSTERED ([EmployeeReducedHoursDetailsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentReducedHoursDetails_EmploymentOfferAcceptedTxn] FOREIGN KEY ([EmployeeReducedHoursDetailsID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO


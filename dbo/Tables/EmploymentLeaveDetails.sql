CREATE TABLE [dbo].[EmploymentLeaveDetails] (
    [EmploymentLeaveDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATxnID]        INT              NULL,
    [LeaveTypeID]              INT              NULL,
    [StartDate]                DATETIME         NULL,
    [EndDate]                  DATETIME         NULL,
    [CreatedOrModifiedDate]    DATETIME         NULL,
    [CreatedBy]                INT              NULL,
    [CompanyID]                TINYINT          NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentLeaveDetails] PRIMARY KEY CLUSTERED ([EmploymentLeaveDetailsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmploymentLeaveDetails_EmploymentOfferAcceptedTxn] FOREIGN KEY ([EmploymentOATxnID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO


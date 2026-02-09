CREATE TABLE [dbo].[HardwareRequestTxn] (
    [HardwareRequestID]    INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]          INT              NOT NULL,
    [DepartmentToPurchase] VARCHAR (100)    NULL,
    [TypeOfComputer]       VARCHAR (50)     NULL,
    [SoftwareToInstall]    VARCHAR (1000)   NULL,
    [ReasonForRequest]     VARCHAR (500)    NULL,
    [SubmittedDate]        DATETIME         NOT NULL,
    [RequestedDate]        DATETIME         NULL,
    [CreatedBy]            INT              NOT NULL,
    [CompanyID]            TINYINT          NULL,
    [IsActive]             BIT              NULL,
    [RequesetStatus]       INT              NULL,
    [CreatedDate]          DATETIME         NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HardwareRequestTxn] PRIMARY KEY CLUSTERED ([HardwareRequestID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_HardwareRequestTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-Pending
2-Approved
3-Reject', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'HardwareRequestTxn', @level2type = N'COLUMN', @level2name = N'RequesetStatus';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1-pending,2-ap[proved,3-rejected', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'HardwareRequestTxn', @level2type = N'COLUMN', @level2name = N'CreatedBy';


GO


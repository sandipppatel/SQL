CREATE TABLE [dbo].[QuickBookTimesheetMaster] (
    [QB_Timesheet_Id]        NVARCHAR (50)    NOT NULL,
    [QB_Employee_Id]         NVARCHAR (50)    NOT NULL,
    [QB_Txn_Number]          NVARCHAR (50)    NULL,
    [QB_Txn_Date]            DATETIME         NULL,
    [QB_Customer_Id]         NVARCHAR (50)    NULL,
    [QB_ItemService_Id]      NVARCHAR (50)    NULL,
    [QB_Total_Minutes]       INT              CONSTRAINT [DF_QuickBookTimesheetMaster_QB_Total_Minutes] DEFAULT ((0)) NOT NULL,
    [QB_Class_Id]            NVARCHAR (50)    NULL,
    [QB_PayRollItemWage_Id]  NVARCHAR (50)    NULL,
    [Is_Billable]            BIT              CONSTRAINT [DF_QuickBookTimesheetMaster_Is_Billable] DEFAULT ((0)) NOT NULL,
    [Is_Billed]              BIT              CONSTRAINT [DF_QuickBookTimesheetMaster_Is_Billed] DEFAULT ((0)) NOT NULL,
    [QB_Creation_Date]       DATETIME         NOT NULL,
    [QB_Modification_Date]   DATETIME         NOT NULL,
    [HRTP_Creation_Date]     DATETIME         NULL,
    [HRTP_Modification_Date] DATETIME         NULL,
    [CompanyId]              INT              DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QuickBookTimesheetMaster] PRIMARY KEY CLUSTERED ([QB_Timesheet_Id] DESC, [QB_Employee_Id] DESC, [CompanyId] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_QuickBookTimesheetMaster_QB_Employee_Id_QB_Txn_Date]
    ON [dbo].[QuickBookTimesheetMaster]([QB_Employee_Id] ASC, [QB_Txn_Date] ASC)
    INCLUDE([QB_Total_Minutes]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_QuickBookTimesheetMaster_QB_Employee_Id]
    ON [dbo].[QuickBookTimesheetMaster]([QB_Employee_Id] ASC)
    INCLUDE([QB_Creation_Date]) WITH (FILLFACTOR = 90);


GO


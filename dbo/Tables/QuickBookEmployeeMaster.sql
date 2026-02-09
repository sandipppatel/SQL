CREATE TABLE [dbo].[QuickBookEmployeeMaster] (
    [QB_Employee_Id]         NVARCHAR (50)    NOT NULL,
    [QB_Employee_Name]       NVARCHAR (50)    NULL,
    [QB_Employee_FirstName]  NVARCHAR (50)    NULL,
    [QB_Employee_MiddleName] NVARCHAR (50)    NULL,
    [QB_Employee_LastName]   NVARCHAR (50)    NULL,
    [QB_Is_Active]           BIT              NOT NULL,
    [QB_SSN]                 NVARCHAR (250)   NULL,
    [QB_Email]               NVARCHAR (100)   NULL,
    [QB_Employee_Type]       NVARCHAR (100)   NULL,
    [QB_Hire_Date]           DATETIME         NULL,
    [QB_Release_Date]        DATETIME         NULL,
    [QB_Payment_Period]      NVARCHAR (100)   NULL,
    [QB_Creation_Date]       DATETIME         NOT NULL,
    [QB_Modification_Date]   DATETIME         NOT NULL,
    [CompanyId]              INT              CONSTRAINT [DF_QuickBookEmployeeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_QuickBookEmployeeMaster] PRIMARY KEY CLUSTERED ([QB_Employee_Id] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_QuickBookEmployeeMaster_CompanyMaster] FOREIGN KEY ([CompanyId]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]) ON DELETE CASCADE NOT FOR REPLICATION
);


GO


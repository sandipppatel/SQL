CREATE TABLE [dbo].[EmploymentMaster] (
    [EmploymentMasterID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [QB_Employee_Id]        NVARCHAR (50)    CONSTRAINT [DF_EmploymentMaster_QB_Employee_Id] DEFAULT ((0)) NULL,
    [EmployeeName]          VARCHAR (150)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmploymentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmployeeId]            VARCHAR (50)     NULL,
    [WeeklyPayroll]         BIT              DEFAULT ((0)) NULL,
    [IsSalaried]            BIT              NULL,
    [PayrollConsultantName] VARCHAR (150)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentMaster] PRIMARY KEY CLUSTERED ([EmploymentMasterID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentMaster_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_EmploymentMaster_QuickBookEmployeeMaster] FOREIGN KEY ([QB_Employee_Id]) REFERENCES [dbo].[QuickBookEmployeeMaster] ([QB_Employee_Id])
);


GO


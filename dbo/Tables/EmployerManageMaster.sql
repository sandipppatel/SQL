CREATE TABLE [dbo].[EmployerManageMaster] (
    [EmployerManageMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [CompanyID]              INT              NOT NULL,
    [DisplayName]            VARCHAR (100)    NOT NULL,
    [IsActive]               BIT              CONSTRAINT [DF_EmployerManageMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]            DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployerManageMaster] PRIMARY KEY CLUSTERED ([EmployerManageMasterId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmployerManageMaster_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO


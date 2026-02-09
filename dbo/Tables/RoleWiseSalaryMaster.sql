CREATE TABLE [dbo].[RoleWiseSalaryMaster] (
    [SalaryID]     INT              IDENTITY (1, 1) NOT NULL,
    [RoleID]       INT              NULL,
    [Year]         INT              NULL,
    [Amount]       NUMERIC (18, 2)  NULL,
    [CreatedBy]    INT              NOT NULL,
    [CreatedDate]  DATETIME         CONSTRAINT [DF_RoleWiseSalaryMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [ModifiedBy]   INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_RoleWiseSalaryMaster_CompanyID] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RoleWiseSalaryMaster] PRIMARY KEY CLUSTERED ([SalaryID] ASC) WITH (FILLFACTOR = 90)
);


GO


CREATE TABLE [dbo].[Trn_Ignore_QB_Emp] (
    [Trn_Ignore_QB_Emp_ID] NUMERIC (18)     IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [QB_Employee_ID]       NVARCHAR (250)   NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_Trn_Ignore_QB_Emp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Trn_Ignore_QB_Emp] PRIMARY KEY CLUSTERED ([Trn_Ignore_QB_Emp_ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


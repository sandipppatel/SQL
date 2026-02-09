CREATE TABLE [dbo].[EmployerStatusMaster] (
    [EmployerStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [EmployerStatusText] VARCHAR (100)    NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmployerStatusMaster] PRIMARY KEY CLUSTERED ([EmployerStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO


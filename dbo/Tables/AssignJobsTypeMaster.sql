CREATE TABLE [dbo].[AssignJobsTypeMaster] (
    [AssignJobsTypeMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [AssignJobsType]         VARCHAR (250)    NOT NULL,
    [CompanyID]              INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AssignJobsTypeMaster] PRIMARY KEY CLUSTERED ([AssignJobsTypeMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO


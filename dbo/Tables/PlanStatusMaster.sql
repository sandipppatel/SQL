CREATE TABLE [dbo].[PlanStatusMaster] (
    [PlanStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [PlanStatusName] VARCHAR (50)     NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PlanStatusMaster] PRIMARY KEY CLUSTERED ([PlanStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO


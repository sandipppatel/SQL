CREATE TABLE [dbo].[AssociatedEmployerStatusMaster] (
    [AssociatedEmployerStatusMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [StatusText]                       NCHAR (10)       NULL,
    [IsActive]                         BIT              NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL
);


GO


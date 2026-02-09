CREATE TABLE [dbo].[DepartmentMaster] (
    [DepartmentID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DepartmentName]        VARCHAR (100)    NOT NULL,
    [DepartmentDescription] VARCHAR (250)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_DepartmentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [IsActive]              BIT              NULL,
    [IsDefault]             BIT              NULL,
    CONSTRAINT [PK_DepartmentMaster] PRIMARY KEY CLUSTERED ([DepartmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


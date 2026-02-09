CREATE TABLE [dbo].[RoleMaster] (
    [RoleID]            INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RoleName]          VARCHAR (100)    NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_RoleMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CompanyUserTypeID] INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RoleMaster] PRIMARY KEY CLUSTERED ([RoleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


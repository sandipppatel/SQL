CREATE TABLE [dbo].[DevPermission] (
    [PermissionID]          INT              IDENTITY (1, 1) NOT NULL,
    [PermissionDescription] NVARCHAR (256)   NOT NULL,
    [WebArea]               NVARCHAR (50)    NULL,
    [MenuID]                INT              NULL,
    [CompanyID]             INT              CONSTRAINT [DF__DevPermissio__Compa__2AC5427E] DEFAULT ((1)) NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [IsActive]              BIT              NULL,
    CONSTRAINT [PK_DevPERMISSIONS] PRIMARY KEY CLUSTERED ([PermissionID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON)
);


GO


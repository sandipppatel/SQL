CREATE TABLE [dbo].[Permission] (
    [PermissionID]          INT              IDENTITY (1, 1) NOT NULL,
    [PermissionDescription] VARCHAR (100)    NOT NULL,
    [WebArea]               VARCHAR (50)     NOT NULL,
    [MenuID]                INT              NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [IsActive]              BIT              NULL,
    CONSTRAINT [PK_PERMISSIONS] PRIMARY KEY CLUSTERED ([PermissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_Permission_MenuMaster] FOREIGN KEY ([MenuID]) REFERENCES [dbo].[MenuMaster] ([MenuID])
);


GO


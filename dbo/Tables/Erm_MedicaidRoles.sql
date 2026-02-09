CREATE TABLE [dbo].[Erm_MedicaidRoles] (
    [RoleId]      INT            IDENTITY (1, 1) NOT NULL,
    [RoleName]    NVARCHAR (100) NULL,
    [Description] NVARCHAR (255) NULL,
    PRIMARY KEY CLUSTERED ([RoleId] ASC)
);


GO


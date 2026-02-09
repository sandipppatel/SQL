CREATE TABLE [dbo].[Erm_MedicaidUsers] (
    [UserId]       INT            IDENTITY (1, 1) NOT NULL,
    [Username]     NVARCHAR (100) NULL,
    [PasswordHash] NVARCHAR (255) NULL,
    [RoleId]       INT            NULL,
    [Email]        NVARCHAR (255) NULL,
    [IsActive]     BIT            DEFAULT ((1)) NULL,
    [CreatedBy]    INT            NOT NULL,
    [CreatedDate]  DATETIME       DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]   INT            NOT NULL,
    [ModifiedDate] DATETIME       NULL,
    PRIMARY KEY CLUSTERED ([UserId] ASC),
    FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Erm_MedicaidRoles] ([RoleId])
);


GO


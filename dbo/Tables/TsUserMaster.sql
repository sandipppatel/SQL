CREATE TABLE [dbo].[TsUserMaster] (
    [TsUserMasterId]      INT              IDENTITY (1, 1) NOT NULL,
    [Name]                NVARCHAR (100)   NOT NULL,
    [Email]               NVARCHAR (255)   NOT NULL,
    [Password]            NVARCHAR (500)   NOT NULL,
    [RoleDetails]         NVARCHAR (50)    NOT NULL,
    [Contact]             NVARCHAR (20)    NOT NULL,
    [Department]          NVARCHAR (500)   NOT NULL,
    [Questions]           NVARCHAR (MAX)   NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_TsUserMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded] NVARCHAR (2048)  NULL,
    [Salt]                VARBINARY (32)   NULL,
    CONSTRAINT [PK_TsUserMaster] PRIMARY KEY CLUSTERED ([TsUserMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO


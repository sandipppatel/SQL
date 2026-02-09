CREATE TABLE [dbo].[MasterPassword] (
    [Id]             INT              IDENTITY (1, 1) NOT NULL,
    [MasterPassword] VARCHAR (50)     NOT NULL,
    [IsActive]       BIT              CONSTRAINT [DF_MasterPassword_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MasterPassword] PRIMARY KEY CLUSTERED ([Id] ASC) WITH (FILLFACTOR = 90)
);


GO


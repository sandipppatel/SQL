CREATE TABLE [dbo].[SecureEmailNewUser] (
    [SecureEmailNewUserId] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]            VARCHAR (50)     NOT NULL,
    [LastName]             VARCHAR (50)     NULL,
    [Email]                VARCHAR (255)    NOT NULL,
    [Password]             NVARCHAR (50)    NOT NULL,
    [IsActive]             BIT              CONSTRAINT [DF_SecureEmailNewUser_IsActive] DEFAULT ((1)) NOT NULL,
    [RegisteredDate]       DATETIME         CONSTRAINT [DF_SecureEmailNewUser_RegisteredDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]         DATETIME         NULL,
    [ModifiedBy]           INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    [PasswordHashEncoded]  NVARCHAR (MAX)   NULL,
    [Salt]                 VARBINARY (32)   NULL,
    CONSTRAINT [PK_SecureEmailNewUser] PRIMARY KEY CLUSTERED ([SecureEmailNewUserId] ASC) WITH (FILLFACTOR = 90)
);


GO


CREATE TABLE [dbo].[EmailVerification] (
    [email]  NVARCHAR (255)   NULL,
    [valid]  BIT              NOT NULL,
    [LinkID] UNIQUEIDENTIFIER NULL
);


GO


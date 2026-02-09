CREATE TABLE [dbo].[EmailForgotPasswordToken] (
    [EmailForgotPasswordTokenId] INT              IDENTITY (1, 1) NOT NULL,
    [Email]                      VARCHAR (255)    NOT NULL,
    [Token]                      NVARCHAR (2000)  NOT NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailForgotPasswordTokenId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO


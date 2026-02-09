CREATE TABLE [dbo].[UserStateTxn] (
    [Id]      INT IDENTITY (1, 1) NOT NULL,
    [StateId] INT NOT NULL,
    [UserId]  INT NOT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC)
);


GO


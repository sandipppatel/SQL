CREATE TABLE [dbo].[UserInvite] (
    [UserInviteID] INT IDENTITY (1, 1) NOT NULL,
    [UserID]       INT NULL,
    [IsDeclined]   BIT NOT NULL,
    FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


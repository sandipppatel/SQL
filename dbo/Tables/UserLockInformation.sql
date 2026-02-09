CREATE TABLE [dbo].[UserLockInformation] (
    [UserID]         INT              NOT NULL,
    [IsLocked]       BIT              NOT NULL,
    [LockedDateTime] DATETIME         NOT NULL,
    [AttemptCount]   INT              NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO


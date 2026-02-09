CREATE TABLE [dbo].[UserBreakTime] (
    [UserStatusID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]       INT              NOT NULL,
    [OutTime]      DATETIME         NULL,
    [InTime]       DATETIME         NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_UserBreakTime_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [Pk_UserStatus] PRIMARY KEY CLUSTERED ([UserStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserStatus_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_UserBreakTime_UserID]
    ON [dbo].[UserBreakTime]([UserID] ASC)
    INCLUDE([OutTime], [InTime]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_UserId_InTime]
    ON [dbo].[UserBreakTime]([UserID] ASC, [InTime] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID_OutTime_InTime]
    ON [dbo].[UserBreakTime]([UserID] ASC, [OutTime] ASC, [InTime] ASC)
    INCLUDE([UserStatusID]) WITH (FILLFACTOR = 85, PAD_INDEX = ON);


GO


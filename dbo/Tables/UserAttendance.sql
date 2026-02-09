CREATE TABLE [dbo].[UserAttendance] (
    [UserAttendanceID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]           INT              NOT NULL,
    [InTime]           DATETIME         NULL,
    [OutTime]          DATETIME         NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_UserAttendance_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [Pk_UserAttendance] PRIMARY KEY CLUSTERED ([UserAttendanceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserAttendance_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [IX_UserAttendance_UserID]
    ON [dbo].[UserAttendance]([UserID] ASC)
    INCLUDE([InTime], [OutTime]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO


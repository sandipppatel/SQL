CREATE TABLE [dbo].[UserActiveFrom] (
    [UserActiveFromID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserActiveFromDate] DATETIME         NULL,
    [UserID]             INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_UserActiveFrom_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserActiveFrom] PRIMARY KEY CLUSTERED ([UserActiveFromID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserActiveFrom_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


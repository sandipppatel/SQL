CREATE TABLE [dbo].[UserActiveTo] (
    [UserActiveToID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserActiveToDate]  DATETIME         NULL,
    [UserID]            INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_UserActiveTo_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [SupportProviderID] INT              NULL,
    CONSTRAINT [PK_UserActiveTo] PRIMARY KEY CLUSTERED ([UserActiveToID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserActiveTo_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO


CREATE TABLE [dbo].[UserIncentive] (
    [UserIncentiveID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]          INT              NOT NULL,
    [IsEligible]      BIT              NOT NULL,
    [EffectiveDate]   DATE             NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_UserIncentive_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserIncentive] PRIMARY KEY CLUSTERED ([UserIncentiveID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserIncentive_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID]) ON DELETE CASCADE
);


GO


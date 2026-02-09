CREATE TABLE [dbo].[UserApiAccess] (
    [UserApiAccessID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]          INT              NOT NULL,
    [ApiPortalID]     INT              NOT NULL,
    [IsAccess]        BIT              CONSTRAINT [DF_UserApiAccess_IsAccess] DEFAULT ((0)) NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_UserApiAccess_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserApiAccess] PRIMARY KEY CLUSTERED ([UserApiAccessID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserApiAccess_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'(Monster = 1, CB = 2, Dice = 3) ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'UserApiAccess', @level2type = N'COLUMN', @level2name = N'ApiPortalID';


GO


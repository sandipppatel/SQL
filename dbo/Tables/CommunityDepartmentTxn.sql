CREATE TABLE [dbo].[CommunityDepartmentTxn] (
    [CommunityDepartmentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityClientID]        INT              NOT NULL,
    [CommunityDepartmentID]    INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityDepartmentTxn] PRIMARY KEY CLUSTERED ([CommunityDepartmentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityDepartmentTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityDepartmentTxn_CommunityDepartmentMaster] FOREIGN KEY ([CommunityDepartmentID]) REFERENCES [dbo].[CommunityDepartmentMaster] ([CommunityDepartmentID])
);


GO


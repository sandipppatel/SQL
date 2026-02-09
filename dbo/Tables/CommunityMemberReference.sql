CREATE TABLE [dbo].[CommunityMemberReference] (
    [CommunityMemberRefID]     INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberRoleTxnID] INT              NOT NULL,
    [RefName]                  VARCHAR (100)    NULL,
    [RefEmail]                 VARCHAR (150)    NULL,
    [RefPhone]                 VARCHAR (20)     NULL,
    [IsActive]                 BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberReference] PRIMARY KEY CLUSTERED ([CommunityMemberRefID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberReference_CommunityMemberRoleTxn] FOREIGN KEY ([CommunityMemberRoleTxnID]) REFERENCES [dbo].[CommunityMemberRoleTxn] ([CommunityMemberRoleTxnID])
);


GO


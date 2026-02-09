CREATE TABLE [dbo].[CommunityGroupMemberReference] (
    [CommunityGroupMemberRefID]     INT              IDENTITY (1, 1) NOT NULL,
    [CommunityGroupMemberRoleTxnID] INT              NOT NULL,
    [RefName]                       VARCHAR (100)    NULL,
    [RefEmail]                      VARCHAR (150)    NULL,
    [RefPhone]                      VARCHAR (20)     NULL,
    [IsActive]                      BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityGroupMemberReference] PRIMARY KEY CLUSTERED ([CommunityGroupMemberRefID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityGroupMemberReference_CommunityGroupMemberRoleTxn] FOREIGN KEY ([CommunityGroupMemberRoleTxnID]) REFERENCES [dbo].[CommunityGroupMemberRoleTxn] ([CommunityGroupMemberRoleTxnID])
);


GO

